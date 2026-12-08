// Keep in sync with the on-device CrisisDetector.
const chinese =
  /(?:想|要|打算|考虑|考慮|准备|準備|试图|試圖|开始|開始|忍不住)(?:要|去)?(?:自[杀殺残殘伤傷]|轻生|輕生)|(?:自[杀殺残殘伤傷]|轻生|輕生)(?:的)?(?:念头|念頭|想法|冲动|衝動|计划|計劃|了)|^\s*(?:自[杀殺残殘伤傷]|轻生|輕生)[。！!]?\s*$|不想(?:再)?活|活不下去|(想|要|打算|准备|準備|决定|決定)(去|要|把自己)?(死|跳楼|跳樓|割腕|结束生命|結束生命|伤害自己|傷害自己)|(结束|結束)(自己|我)(的)?生命|想一死了之/u;
const english =
  /\b(i(?:'m| am)? (?:feeling )?suicidal|i (?:really )?(?:want|wish) to die|i (?:do not|don't) want to (?:live|be alive)|i wish i (?:were|was) dead|i feel suicidal|suicidal thoughts|(?:to|will|might|may|gonna|could|considering|about|of|like) (?:kill(?:ing)?|hurt(?:ing)?|harm(?:ing)?|cut(?:ting)?) myself|(?:to|will|might|of|considering) (?:end(?:ing)?|tak(?:e|ing)) my (?:own )?life|(?:attempt(?:ed|ing)?|commit(?:ting)?|contemplat(?:ing|e)|consider(?:ing)?|planning|thinking (?:about|of)) suicide|(?:want to|urge to|thinking (?:of|about)) self[- ]harm)\b/iu;
export function detectsCrisis(content: string) {
  return chinese.test(content) ||
    english.test(content.replaceAll("’", "'").replace(/\s+/gu, " "));
}
