/* bofserver — "Acme License Server" (servicio de demostración)
 *
 * VULNERABLE A PROPÓSITO: stack buffer overflow clásico de 32 bits.
 * - Compilado sin stack canary (-fno-stack-protector)
 * - Pila ejecutable (-z execstack)  -> el shellcode en la pila se ejecuta
 * - Sin PIE (-no-pie)               -> direcciones estáticas (gadget jmp esp fijo)
 *
 * Escucha en el puerto 9999/TCP. Lee la entrada del cliente en un buffer
 * pequeño con un tamaño mayor -> desbordamiento y control de EIP.
 *
 * La función gadget() existe solo para incluir la instrucción `jmp esp`
 * (bytes FF E4) en una dirección estática y conocida del binario, tal y
 * como se hace en los CTF/OSCP para saltar a la pila.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <arpa/inet.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <signal.h>

#define PORT 9999

/* Trampolín: contiene la instrucción `jmp esp` (0xff 0xe4).
   Al ser -no-pie, su dirección es fija; encuéntrala con objdump. */
void gadget(void) {
    asm("jmp *%esp");
}

void handle(int client) {
    char buffer[512];
    char banner[] =
        "===================================================\n"
        " Acme License Server v1.0\n"
        " Introduce tu clave de licencia:\n"
        "===================================================\n";
    send(client, banner, strlen(banner), 0);

    /* VULNERABLE: se leen hasta 4096 bytes en un buffer de 512 */
    ssize_t n = recv(client, buffer, 4096, 0);
    if (n > 0) {
        char ok[] = "Procesando licencia...\n";
        send(client, ok, strlen(ok), 0);
    }
    /* al retornar handle(), la dirección de retorno desbordada toma control */
}

int main(void) {
    int s, c;
    struct sockaddr_in addr;
    signal(SIGCHLD, SIG_IGN);
    setvbuf(stdout, NULL, _IONBF, 0);

    s = socket(AF_INET, SOCK_STREAM, 0);
    int opt = 1;
    setsockopt(s, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));

    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = INADDR_ANY;
    addr.sin_port = htons(PORT);

    if (bind(s, (struct sockaddr *)&addr, sizeof(addr)) < 0) { perror("bind"); exit(1); }
    listen(s, 10);
    printf("[*] Acme License Server escuchando en 0.0.0.0:%d\n", PORT);

    while ((c = accept(s, NULL, NULL)) >= 0) {
        if (fork() == 0) {      /* hijo: maneja la conexión */
            close(s);
            handle(c);
            close(c);
            exit(0);
        }
        close(c);
    }
    return 0;
}
