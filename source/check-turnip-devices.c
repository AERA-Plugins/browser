/* SPDX-License-Identifier: Apache-2.0 */
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "freedreno_dev_info.h"
int main(void) {
 const struct fd_dev_id exact={.gpu_id=6721,.chip_id=0x43020100};
 const struct fd_dev_id fused={.chip_id=0x123443020100};
 const struct fd_dev_id unknown={.chip_id=0x4302fe00};
 const struct fd_dev_id a730={.chip_id=0x07030001};
 const struct fd_dev_id a740={.chip_id=0x43050a01};
 const struct fd_dev_id a830={.chip_id=0x44050001};
 const struct fd_dev_id a825={.gpu_id=6830,.chip_id=0x44030000};
 const struct fd_dev_info *a825_info=fd_dev_info_raw(&a825);
 assert(a825_info && a825_info->chip==8);
 assert(a825_info->num_ccu==4 && a825_info->num_slices==2);
 assert(a825_info->tile_align_w==64 && a825_info->tile_align_h==32);
 assert(a825_info->cs_shared_mem_size==64*1024);
 assert(a825_info->props.sysmem_per_ccu_depth_cache_size==96*1024);
 assert(strcmp(fd_dev_name(&a825),"Adreno (TM) 825")==0);
 const struct fd_dev_id bad_a825={.chip_id=0x440300ff};
 assert(!fd_dev_info_raw(&bad_a825));
 const struct fd_dev_info *info=fd_dev_info_raw(&exact);
 assert(info && info->chip==7 && info->num_ccu==1);
 assert(info->tile_align_w==64 && info->tile_align_h==16);
 assert(fd_dev_info_raw(&fused)==info);
 assert(!fd_dev_info_raw(&unknown));
 assert(fd_dev_info_raw(&a730));
 assert(fd_dev_info_raw(&a740));
 assert(fd_dev_info_raw(&a830));
 printf("PASS: %s exact/fused IDs, A825 configured, A730/A740/A830 preserved, unknown ID rejected\n",fd_dev_name(&exact));
}
