// SPDX-License-Identifier: GPL-2.0-or-later
// SPDX-FileCopyrightText: 2026 SonicDE contributors

#include <Sonic/Logging/Log>

// Default component of the kio_smb_static archive: the linker only takes it into a binary
// that doesn't declare its own.
SONIC_LOGGING_COMPONENT("org.sonicde.frameworks.io-extras.smb")
