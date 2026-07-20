/* backup — utilidad de respaldo de la web (Acme Corp)
 *
 * VULNERABLE A PROPÓSITO: es SUID root y ejecuta `tar` SIN ruta absoluta,
 * por lo que `tar` se resuelve usando la variable de entorno PATH.
 * Un usuario puede colocar un binario `tar` malicioso primero en su PATH
 * y ejecutarlo con privilegios de root (PATH hijacking).
 */
#include <stdlib.h>
#include <unistd.h>

int main(void) {
    setuid(0);
    setgid(0);
    /* Respaldo del webroot. Nota: 'tar' sin ruta absoluta -> PATH hijacking */
    system("tar -czf /tmp/webroot-backup.tgz /opt/webapp 2>/dev/null");
    return 0;
}
