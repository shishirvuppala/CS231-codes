#include <algorithm>
#include <iterator>
#include <map>

#include "cache.h"
#include "util.h"

std::map<CACHE*,std::vector<bool>> nruBits;

void CACHE::initialize_replacement() {
  nruBits[this] = std::vector<bool>(NUM_SET * NUM_WAY);
  for (int i=0; i < NUM_SET * NUM_WAY; i++) {
    nruBits[this][i] = false;
  }
}

// find replacement victim
uint32_t CACHE::find_victim(uint32_t cpu, uint64_t instr_id, uint32_t set, const BLOCK* current_set, uint64_t ip, uint64_t full_addr, uint32_t type)
{
  std::vector<uint32_t> candidates;

  for (uint32_t i=0; i < NUM_WAY; i++) {
    if (nruBits[this][set * NUM_WAY + i] == false) {
      candidates.push_back(i);
    }
  }

  if(candidates.empty()){
    for(uint32_t i=0; i < NUM_WAY; i++){
      nruBits[this][set * NUM_WAY + i] = false;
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
  nruBits[this][set * NUM_WAY + way] = true; 
}

void CACHE::replacement_final_stats() {}
