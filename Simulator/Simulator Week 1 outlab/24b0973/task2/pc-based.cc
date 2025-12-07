#include <algorithm>
#include <iterator>
#include <map>

#include "cache.h"
#include "util.h"

std::vector<uint8_t> pcbasedBits(65536);

void CACHE::initialize_replacement() {
  for (int i=0; i < 65536; i++) {
    pcbasedBits[i] = 0;
  }
}

// find replacement victim
uint32_t CACHE::find_victim(uint32_t cpu, uint64_t instr_id, uint32_t set, const BLOCK* current_set, uint64_t ip, uint64_t full_addr, uint32_t type)
{
  std::vector<uint32_t> candidates;
  uint8_t mincount = 255;
  
  for (uint32_t i=0; i < NUM_WAY; i++) {
    if(mincount > pcbasedBits[(this->block[set * NUM_WAY + i]).ip%65536]){
      mincount = pcbasedBits[(this->block[set * NUM_WAY + i]).ip%65536];
    }
  }

  for (uint32_t i=0; i < NUM_WAY; i++) {
    if(pcbasedBits[(this->block[set * NUM_WAY + i]).ip%65536] == mincount){
      candidates.push_back(i);
    }
  }
  uint32_t victim = candidates[rand() % candidates.size()];

  return victim;
}

// called on every cache hit and cache fill
void CACHE::update_replacement_state(uint32_t cpu, uint32_t set, uint32_t way, uint64_t full_addr, uint64_t ip, uint64_t victim_addr, uint32_t type,
                                     uint8_t hit)
{
  if (hit && type == WRITEBACK)  {
    return;
  }
  if(hit){
    if(pcbasedBits[(this->block[set * NUM_WAY + way].ip)%65536] < 255) pcbasedBits[this->block[set * NUM_WAY + way].ip%65536]++;
  }
  else{
    if(pcbasedBits[(this->block[set * NUM_WAY + way]).ip%65536] > 0) pcbasedBits[this->block[set * NUM_WAY + way].ip%65536]--;
  }
}

void CACHE::replacement_final_stats() {}
