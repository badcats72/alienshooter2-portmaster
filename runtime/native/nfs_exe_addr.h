/* Alien Shooter 2: Reloaded (GOG AlienShooter.exe, 2,166,784 bytes, built 2009-03-13).
 *
 * The NFSU2 runtime this comes from names SPEED2.EXE code by address (NFS_VA(0x...), sub_XXXXXXXX
 * wrappers). None of those addresses is code in AlienShooter.exe: NFS_VA() gives an address no guest
 * call or return ever has, so every NFSU2-specific branch stays off. */
#ifndef NFS_EXE_ADDR_H
#define NFS_EXE_ADDR_H

#define NFS_VA(x) 0xFFFFFFF0u

#define NFS_EXE_ID "as2-gog"
#define NFS_EXE_NAME "AlienShooter.exe"
#define NFS_EXE_SIZE 2166784u
#define NFS_EXE_BUILT_FOR "AS2_EXE_BUILT_FOR=as2-gog:2166784"   /* read by the launcher */

#endif
