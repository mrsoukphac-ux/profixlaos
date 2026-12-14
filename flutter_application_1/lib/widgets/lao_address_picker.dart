import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

/// Complete Lao Administrative Hierarchy:
/// All 18 Provinces (ແຂວງ) -> All 148 Official Districts (ເມືອງ) -> Villages (ບ້ານ)
class LaoLocationData {
  LaoLocationData._();

  static const Map<String, Map<String, List<String>>> hierarchy = {
    // 1. ນະຄອນຫຼວງວຽງຈັນ (9 ເມືອງ)
    'ນະຄອນຫຼວງວຽງຈັນ': {
      'ເມືອງຈັນທະບູລີ': [
        'ບ້ານຫັດສະດີ', 'ບ້ານອານຸ', 'ບ້ານສີຫອມ', 'ບ້ານໜອງປິງ', 'ບ້ານດົງປາລານ',
        'ບ້ານໂພນຕ້ອງ', 'ບ້ານສີສະຫວາດ', 'ບ້ານທ່ុងຂັນຄຳ', 'ບ້ານຮ່ອງຄ້າ', 'ບ້ານສາຍລົມ',
        'ບ້ານຊຽງຍືນ', 'ບ້ານມີໄຊ', 'ບ້ານໜອງທາເໜືອ', 'ບ້ານໜອງທາໃຕ້', 'ບ້ານຫ້ວຍຫົງ',
      ],
      'ເມືອງສີໂຄດຕະບອງ': [
        'ບ້ານສີໄຄ', 'ບ້ານວັດໄຕໃຫຍ່', 'ບ້ານວັດໄຕນ້ອຍ', 'ບ້ານໜອງດ້ວງ', 'ບ້ານທ່າດິນແດງ',
        'ບ້ານໜອງບຶກ', 'ບ້ານໂພນສົມບູນ', 'ບ້ານອຸບມຸງ', 'ບ້ານປາກທ້າງ', 'ບ້ານໜອງແຕ່ງ',
        'ບ້ານດົງນາໂຊກ', 'ບ້ານຈັນສະຫວ່າງ', 'ບ້ານໂນນຂີ້ເຫຼັກ', 'ບ້ານນາເລົ່າ', 'ບ້ານ אາກາດ',
      ],
      'ເມືອງໄຊເສດຖາ': [
        'ບ້ານໂພນສະອາດ', 'ບ້ານທາດຫຼວງກາງ', 'ບ້ານທາດຫຼວງເໜືອ', 'ບ້ານທາດຫຼວງໃຕ້', 'ບ້ານໂພນທັນ',
        'ບ້ານໜອງບອນ', 'ບ້ານໂພນເຄັງ', 'ບ້ານຫົວຂົວ', 'ບ້ານໂນນຄໍ້', 'ບ້ານຄຳຮຸ່ງ',
        'ບ້ານໜອງໜ່ຽງ', 'ບ້ານອາມອນ', 'ບ້ານໂນນສະຫວ່າງ', 'ບ້ານໂພນພະເນົາ', 'ບ້ານວຽງຈະເລີນ',
        'ບ້ານໄຊຍະມຸງຄຸນ', 'ບ້ານນາໄຊ', 'ບ້ານຝາຍ', 'ບ້ານໂຊກໃຫຍ່', 'ບ້ານໂຊກນ້ອຍ',
      ],
      'ເມືອງສີສັດຕະນາກ': [
        'ບ້ານສີສັດຕະນາກ', 'ບ້ານດົງປ່າລານທ່າ', 'ບ້ານໂພນສີນວນ', 'ບ້ານໂພນປ່າເປົ້າ', 'ບ້ານທ່າພະລານໄຊ',
        'ບ້ານສວນມອນ', 'ບ້ານບຶງຂະຫຍອງ', 'ບ້ານວັດນາກ', 'ບ້ານໂພນສະຫວັນ', 'ບ້ານດອນກອຍ',
        'ບ້ານດອນປ່າໃໝ່', 'ບ້ານ סokປ່າຫຼວງ', 'ບ້ານໜອງຈັນ', 'ບ້ານເກົ້າຍອດ', 'ບ້ານຫາຍໂສກ',
      ],
      'ເມືອງນາຊາຍທອງ': [
        'ບ້ານນາຊາຍທອງ', 'ບ້ານສີເກີດ', 'ບ້ານດົງລານ', 'ບ້ານໜອງຄັນຄູ', 'ບ້ານຫົວຊ້າງ',
        'ບ້ານ אີ່ໄລເໜືອ', 'ບ້ານອີ່ໄລໃຕ້', 'ບ້ານນາຂ່າ', 'ບ້ານໂພນມ່ວງ', 'ບ້ານດົງຊຽງດີ',
      ],
      'ເມືອງໄຊທານີ': [
        'ບ້ານດົງໂດກ', 'ບ້ານຕານມີໄຊ', 'ບ້ານຄຳຮຸ່ງ', 'ບ້ານຊ້າງຄູ້', 'ບ້ານໂນນສະອາດ',
        'ບ້ານດອນໜູນ', 'ບ້ານທ່າງ່ອນ', 'ບ້ານຫ້ວຍຫົງ', 'ບ້ານສະພັງເມີກ', 'ບ້ານໂພນງາມ',
        'ບ້ານໄຊສະຫວ່າງ', 'ບ້ານດົງສ້າງຫີນ', 'ບ້ານນາທົ່ມ', 'ບ້ານໂນນແຕ້', 'ບ້ານລາດຄວາຍ',
      ],
      'ເມືອງຫາດຊາຍຟອງ': [
        'ບ້ານທ່ານາແລ້ງ', 'ບ້ານຫາດຊາຍຂາວ', 'ບ້ານດົງໂພສີ', 'ບ້ານສາລາຄຳ', 'ບ້ານໜອງໄຮ',
        'ບ້ານທ່າເດື່ອ', 'ບ້ານບໍ່ໂອ', 'ບ້ານຫ້ອມ', 'ບ້ານສີຖານໃຕ້', 'ບ້ານໜອງແວງ',
      ],
      'ເມືອງສັງທອງ': [
        'ບ້ານເພຍລາດ', 'ບ້ານປາກຕອນ', 'ບ້ານນາທ່ຽມ', 'ບ້ານຫີນລັບ', 'ບ້ານໂຄກແຫ້',
        'ບ້ານນາສາວນາງ', 'ບ້ານທ່ານາສາ', 'ບ້ານວັງມ້າ',
      ],
      'ເມືອງປາກງື່ມ': [
        'ບ້ານທ່າຊ້າງ', 'ບ້ານດອນກອຍ', 'ບ້ານໝາກນາວ', 'ບ້ານໂນນຊາຍ', 'ບ້ານນາຊອນ',
        'ບ້ານປາກງື່ມ', 'ບ້ານເວີນຄຳ', 'ບ້ານດົງກະລຶມ',
      ],
    },

    // 2. ແຂວງຈຳປາສັກ (10 ເມືອງຄົບ)
    'ແຂວງຈຳປາສັກ': {
      'ນະຄອນປາກເຊ': [
        'ບ້ານຫຼັກເມືອງ', 'ບ້ານໂພນກຸງ', 'ບ້ານສະໜາມໄຊ', 'ບ້ານໂພນສະຫວັນ', 'ບ້ານຫ້ວຍຍາງ',
        'ບ້ານໂພນໄຊ', 'ບ້ານທ່າຫີນ', 'ບ້ານທ່າລາດ', 'ບ້ານແກ້ງກອກ', 'ບ້ານໂນນສະຫວັນ',
        'ບ້ານຫົວເຊ', 'ບ້ານດອນເຂາະ', 'ບ້ານຫຼັກ 5', 'ບ້ານຫຼັກ 8', 'ບ້ານໂພນງາມ',
      ],
      'ເມືອງຊະນະສົມບູນ': [
        'ບ້ານຊະນະສົມບູນ', 'ບ້ານສະເຫຼີມສຸກ', 'ບ້ານປາກຊອນ', 'ບ້ານດອນຊາດ', 'ບ້ານນາຂາມ',
        'ບ້ານຂະໜາດ', 'ບ້ານຫາດຂີ້ໝື່ນ', 'ບ້ານໂພນຕານ',
      ],
      'ເມືອງບາຈຽງຈະເລີນສຸກ': [
        'ບ້ານບາຈຽງ', 'ບ້ານຫຼັກ 19', 'ບ້ານຫຼັກ 21', 'ບ້ານຫ້ວຍແກ້ງ', 'ບ້ານໜອງບົວທອງ',
        'ບ້ານໂພນສະອາດ', 'ບ້ານທົ່ງກາບ', 'ບ້ານແກ້ງຍາວ',
      ],
      'ເມືອງປາກຊ່ອງ': [
        'ບ້ານປາກຊ່ອງ', 'ບ້ານຫຼັກ 40', 'ບ້ານຫ້ວຍກອງ', 'ບ້ານໜອງຫຼວງ', 'ບ້ານທົ່ງເສັດ',
        'ບ້ານກອງຕຸ່ນ', 'ບ້ານຫຼັກ 35', 'ບ້ານໜອງກັນ', 'ບ້ານບາງຟານ',
      ],
      'ເມືອງປະທຸມພອນ': [
        'ບ້ານປະທຸມພອນ', 'ບ້ານຫຼັກ 30', 'ບ້ານຫຼັກ 48', 'ບ້ານຂະໜວນ', 'ບ້ານທ່າໂທດ',
        'ບ້ານໜອງຫີນ', 'ບ້ານນາບອນ', 'ບ້ານກຽດໂງ້ງ',
      ],
      'ເມືອງໂພນທອງ': [
        'ບ້ານໂພນທອງ', 'ບ້ານວັງເຕົ່າ', 'ບ້ານດອນຈັນ', 'ບ້ານດູ່', 'ບ້ານໂນນສະຫວ່າງ',
        'ບ້ານ א່າງຄຳ', 'ບ້ານໜອງפານ', 'ບ້ານສະໝໍລຽບ', 'ບ້ານຄັນແຍງ',
      ],
      'ເມືອງຈຳປາສັກ': [
        'ບ້ານຈຳປາສັກ', 'ບ້ານວັດພູ', 'ບ້ານໜອງວຽງ', 'ບ້ານດອນຕະລາດ', 'ບ້ານໂນນສັງ',
        'ບ້ານຄັນເກິງ', 'ບ້ານ מעלהທາດ', 'ບ້ານໜອງບົວ',
      ],
      'ເມືອງສຸຂຸມາ': [
        'ບ້ານສຸຂຸມາ', 'ບ້ານບຸ່ງແກ້ວ', 'ບ້ານຫ້ວຍໄຜ່', 'ບ້ານທ່າຄໍ້', 'ບ້ານໂນນແດງ',
        'ບ້ານນາຫົວບໍ່', 'ບ້ານปากເຊບັ້ງליון',
      ],
      'ເມືອງມູນລະປາໂມກ': [
        'ບ້ານມູນລະປາໂມກ', 'ບ້ານນາດີ', 'ບ້ານດອນຮີ', 'ບ້ານຫາດຊາຍຄູນ', 'ບ້ານໂນນສະຫວັນ',
        'ບ້ານປາກກະດັນ',
      ],
      'ເມືອງໂຂງ': [
        'ບ້ານເມືອງແສນ', 'ບ້ານດອນໂຂງ', 'ບ້ານດອນເດດ', 'ບ້ານດອນຄອນ', 'ບ້ານນາກະສັງ',
        'ບ້ານຫາດຊາຍຄູນ', 'ບ້ານຫົວໂຂງ', 'ບ້ານຫຼັກ 2', 'ບ້ານທ່າມ່ວງ','ບ້ານຊຽງຫວາງ','ບ້ານກາງໂຂງ'
      ],
    },

    // 3. ແຂວງສະຫວັນນະເຂດ (15 ເມືອງຄົບ)
    'ແຂວງສະຫວັນນະເຂດ': {
      'ນະຄອນໄກສອນ ພົມວິຫານ': [
        'ບ້ານນາເລົ່າ', 'ບ້ານໂພນສະຫວ່າງ', 'ບ້ານໄຊຍະມຸງຄຸນ', 'ບ້ານທ່າແຮ່', 'ບ້ານສຸນັນທາ',
        'ບ້ານລັດຕະນະລັງສີ', 'ບ້ານຫົວເມືອງ', 'ບ້ານໜອງຜື', 'ບ້ານໂພນສິມ', 'ບ້ານດົງດຳດວນ',
        'ບ້ານນາແກ', 'ບ້ານສົມສະຫວາດ',
      ],
      'ເມືອງອຸທຸມພອນ': [
        'ບ້ານເຊໂນ', 'ບ້ານໂພນສະອາດ', 'ບ້ານນາແກ', 'ບ້ານໄຊສົມບູນ', 'ບ້ານໂນນສomboun',
        'ບ້ານດົງໝາກໄຟ', 'ບ້ານໜອງບົວ', 'ບ້ານທ່າວັດ',
      ],
      'ເມືອງອາດສະພັງທອງ': [
        'ບ້ານດົງເຫັນ', 'ບ້ານນາ赖', 'ບ້ານໂພນງາມ', 'ບ້ານກຸດຫ້ອຍ', 'ບ້ານສະພັງທອງ',
      ],
      'ເມືອງພີນ': [
        'ບ້ານພີນ', 'ບ້ານແກ້ງກອກ', 'ບ້ານນາທອງ', 'ບ້ານດົງມוט', 'ບ້ານຫ້ວຍຫອຍ',
      ],
      'ເມືອງເຊໂປນ': [
        'ບ້ານເຊໂປນ', 'ບ້ານແດນສະຫວັນ', 'ບ້ານລາວບາວ', 'ບ້ານນາບໍ່', 'ບ້ານດົງສະຫວັນ',
      ],
      'ເມືອງນອງ': [
        'ບ້ານນອງ', 'ບ້ານປ໊ະຕາງ', 'ບ້ານລະເບົາ', 'ບ້ານແກ້ງຫຼວງ',
      ],
      'ເມືອງທ່າປາງທອງ': [
        'ບ້ານທ່າປາງທອງ', 'ບ້ານמעלהໄຊ', 'ບ້ານໂນນສັງ', 'ບ້ານນາמרק',
      ],
      'ເມືອງສອງຄອນ': [
        'ບ້ານປາກຊ່ອງ', 'ບ້ານລະຫານ້ຳ', 'ບ້ານທ່າຂ້າມ', 'ບ້ານໜອງບົວທອງ', 'ບ້ານດົງขวาง',
      ],
      'ເມືອງຈຳພອນ': [
        'ບ້ານແກ້ງກອກ', 'ບ້ານໜອງຫຼວງ', 'ບ້ານຕາເລີຍ', 'ບ້ານໂພນມ່ວງ', 'ບ້ານຂາມເฒົ້າ',
      ],
      'ເມືອງຊົນນະບູລີ': [
        'ບ້ານຊົນນະບູລີ', 'ບ້ານນາຄຳ', 'ບ້ານດົງບັງ', 'ບ້ານທ່າ אີ່',
      ],
      'ເມືອງໄຊບູລີ': [
        'ບ້ານໄຊບູລີ', 'ບ້ານທ່າຄໍ້', 'ບ້ານນາຊາຍ', 'ບ້ານປາກເຊບັ້ງໄຟ', 'ບ້ານດອນຍາງ',
      ],
      'ເມືອງວິລະບູລີ': [
        'ບ້ານວິລະບູລີ', 'ບ້ານນາທອງ', 'ບ້ານບໍ່ຄຳ', 'ບ້ານמעלהຄຳ',
      ],
      'ເມືອງອາດສະພອນ': [
        'ບ້ານອາດສະພອນ', 'ບ້ານນາກຸດຈານ', 'ບ້ານໂພນແພງ', 'ບ້ານດົງກະສິນ',
      ],
      'ເມືອງໄຊພູທອງ': [
        'ບ້ານໄຊພູທອງ', 'ບ້ານທ່າດ່ານ', 'ບ້ານໂພນທອງ', 'ບ້ານໜອງເຮືອທອງ',
      ],
      'ເມືອງພະລານໄຊ': [
        'ບ້ານພະລານໄຊ', 'ບ້ານນາຊ้าง', 'ບ້ານໂພນໄຊ', 'ບ້ານດົງໝາກຍາງ',
      ],
    },

    // 4. ແຂວງຫຼວງພະບາງ (12 ເມືອງຄົບ)
    'ແຂວງຫຼວງພະບາງ': {
      'ນະຄອນຫຼວງພະບາງ': [
        'ບ້ານຊຽງທອງ', 'ບ້ານວິຊຸນ', 'ບ້ານພູຊ້າງຄຳ', 'ບ້ານນາສ້າງເຫວີຍ', 'ບ້ານມະໂນ',
        'ບ້ານໂພນເພັງ', 'ບ້ານທາດຫຼວງ', 'ບ້ານໂຄມຂວາງ', 'ບ້ານປ່ອງຄຳ', 'ບ້ານໂພນສະອາດ',
        'ບ້ານຜາໂອ', 'ບ້ານดອນໃໝ່',
      ],
      'ເມືອງຊຽງເງິນ': ['ບ້ານຊຽງເງິນ', 'ບ້ານກິ່ວກະຈຳ', 'ບ້ານປາກຂານ', 'ບ້ານສົບຮຸນ', 'ບ້ານນາຄຳ'],
      'ເມືອງນານ': ['ບ້ານນານ', 'ບ້ານປາກຊີ', 'ບ້ານນາຟ້າ', 'ບ້ານສີບຸນເຮືອງ', 'ບ້ານໂພນໄຊ'],
      'ເມືອງປາກອູ': ['ບ້ານປາກອູ', 'ບ້ານຊ່າງໄຫ', 'ບ້ານຫາດຊວຍ', 'ບ້ານປາກເຊືອງ', 'ບ້ານລາດຫານ'],
      'ເມືອງນ້ຳບາກ': ['ບ້ານນ້ຳບາກ', 'ບ້ານໂພນໄຊ', 'ບ້ານນາໝໍ້', 'ບ້ານຟ້າ', 'ບ້ານນ້ຳຖ້ວມ'],
      'ເມືອງງອຍ': ['ບ້ານໜອງຂຽວ', 'ບ້ານງອຍເກົ່າ', 'ບ້ານສົບຮຸນ', 'ບ້ານຫາດສາ', 'ບ້ານເມືອງງອຍ'],
      'ເມືອງປາກແຊງ': ['ບ້ານປາກແຊງ', 'ບ້ານສົບແจກ', 'ບ້ານຫາດຍາວ', 'ບ້ານນາຄູນ'],
      'ເມືອງໂພນໄຊ': ['ບ້ານໂພນໄຊ', 'ບ້ານຫ້ວຍກິ່ງ', 'ບ້ານນາບໍ່', 'ບ້ານປາກງາ'],
      'ເມືອງຈອມເພັດ': ['ບ້ານຊຽງແມນ', 'ບ້ານຈອມເພັດ', 'ບ້ານນາຂາມ', 'ບ້ານຫາດສ້ຽວ'],
      'ເມືອງວຽງຄຳ': ['ບ້ານວຽງຄຳ', 'ບ້ານປາກມວນ', 'ບ້ານນາຊອນ', 'ບ້ານຫ້ວຍໂຄນ'],
      'ເມືອງພູຄູນ': ['ບ້ານພູຄູນ', 'ບ້ານສາລາພູຄູນ', 'ບ້ານກິ່ວລະມັງ', 'ບ້ານນາבו'],
      'ເມືອງໂພນທອງ': ['ບ້ານໂພນທອງ', 'ບ້ານמעלהທອງ', 'ບ້ານຫ້ວຍມ້າ', 'ບ້ານນາແວ່ນ'],
    },

    // 5. ແຂວງວຽງຈັນ (11 ເມືອງຄົບ)
    'ແຂວງວຽງຈັນ': {
      'ເມືອງໂພນໂຮງ': [
        'ບ້ານໂພນໂຮງ', 'ບ້ານນາຊູ', 'ບ້ານໂພນໝີ', 'ບ້ານນາເລົ່າ', 'ບ້ານຫີນຫົວເສືອ',
        'ບ້ານສົມສະໜຸກ', 'ບ້ານໂພນສະຫວາດ', 'ບ້ານນາຂ່າ',
      ],
      'ເມືອງທຸລະຄົມ': [
        'ບ້ານເກິນ', 'ບ້ານນາເພີຍ', 'ບ້ານໂພນງາມ', 'ບ້ານທ່າລາດ', 'ບ້ານນາנokຂຸ້ມ',
        'ບ້ານຫາດສວນ', 'ບ້ານໂນນສະຫວ່າງ',
      ],
      'ເມືອງແກ້ວອຸດົມ': [
        'ບ້ານທ່າລາດ', 'ບ້ານແກ້ວອຸດົມ', 'ບ້ານພູເຂົາຄຳ', 'ບ້ານນາ מון', 'ບ້ານຫ້ວຍລຽນ',
      ],
      'ເມືອງກາສີ': [
        'ບ້ານກາສີ', 'ບ້ານນາໝໍ້', 'ບ້ານ치앙', 'ບ້ານນ້ຳແກ່ນ', 'ບ້ານໂພນທອງ',
      ],
      'ເມືອງວັງວຽງ': [
        'ບ້ານວັງວຽງ', 'ບ້ານສະຫວ່າງ', 'ບ້ານວຽງແກ້ວ', 'ບ້ານໂພນເພັງ', 'ບ້ານຫ້ວຍແຍ້',
        'ບ້ານນາທອງ', 'ບ້ານຜາຕັ້ງ', 'ບ້ານמונגຄຸນ',
      ],
      'ເມືອງເຟືອງ': [
        'ບ້ານເຟືອງ', 'ບ້ານໂນນຫີນແຮ່', 'ບ້ານນາອ່າງ', 'ບ້ານຜາສັງ', 'ບ້ານໂພນໄຊ',
      ],
      'ເມືອງຊະນະຄາມ': [
        'ບ້ານຊະນະຄາມ', 'ບ້ານປາກມີ້', 'ບ້ານດອນຫຍ້າ', 'ບ້ານນາສັງ', 'ບ້ານຫາດדון',
      ],
      'ເມືອງແມດ': [
        'ບ້ານແມດ', 'ບ້ານນາປຸງ', 'ບ້ານຫ້ວຍחי', 'ບ້ານປາກຍາງ',
      ],
      'ເມືອງວຽງຄຳ': [
        'ບ້ານນາຊວງ', 'ບ້ານໂນນສະຫວ່າງ', 'ບ້ານວຽງຄຳ', 'ບ້ານໜອງເປັດ', 'ບ້ານໂພນມ່ວງ',
      ],
      'ເມືອງຫີນເຫີບ': [
        'ບ້ານຫີນເຫີບ', 'ບ້ານນາຊໍາ', 'ບ້ານວັງມົນ', 'ບ້ານໂພນທອງ',
      ],
      'ເມືອງໝື່ນ': [
        'ບ້ານໝື່ນ', 'ບ້ານນາຄຳ', 'ບ້ານໂພນສະອາດ', 'ບ້ານນ້ຳຍອນ',
      ],
    },

    // 6. ແຂວງຄຳມ່ວນ (10 ເມືອງຄົບ)
    'ແຂວງຄຳມ່ວນ': {
      'ເມືອງທ່າແຂກ': [
        'ບ້ານທ່າແຂກກາງ', 'ບ້ານນາບົງ', 'ບ້ານຈອມທອງ', 'ບ້ານໂພນສະໜາມ', 'ບ້ານໜອງບົວ',
        'ບ້ານດົງໃຕ້', 'ບ້ານמעלהທ່າ', 'ບ້ານສຸກສະຫວັນ', 'ບ້ານຫຼັກ 3',
      ],
      'ເມືອງມະຫາໄຊ': ['ບ້ານມະຫາໄຊ', 'ບ້ານໂພນໄຊ', 'ບ້ານນາວາງ', 'ບ້ານກະຕະ'],
      'ເມືອງໜອງບົກ': ['ບ້ານໜອງບົກ', 'ບ້ານນາວາງ', 'ບ້ານດົງກະສິນ', 'ບ້ານໂພນສາວເອ້'],
      'ເມືອງຫີນບູນ': ['ບ້ານຫີນບູນ', 'ບ້ານປາກຫີນບູນ', 'ບ້ານສອງຫ້ອງ', 'ບ້ານທ່າໂທດ'],
      'ເມືອງຍົມມະລາດ': ['ບ້ານຍົມມະລາດ', 'ບ້ານນາלונג', 'ບ້ານທ່າמעלה', 'ບ້ານໂພນແພງ'],
      'ເມືອງບົວລະພາ': ['ບ້ານບົວລະພາ', 'ບ້ານນາພະນັງ', 'ບ້ານຫຼັງຄັງ'],
      'ເມືອງນາກາຍ': ['ບ້ານນາກາຍ', 'ບ້ານອຸດົມສຸກ', 'ບ້ານທ່າໄຜ່'],
      'ເມືອງເຊບັ້ງໄຟ': ['ບ້ານເຊບັ້ງໄຟ', 'ບ້ານຂົວເຊ', 'ບ້ານຫາດຄຳດີ'],
      'ເມືອງໄຊບົວທອງ': ['ບ້ານໄຊບົວທອງ', 'ບ້ານນາຄຳ', 'ບ້ານໂພນສະອາດ'],
      'ເມືອງຄູນຄຳ': ['ບ້ານຄູນຄຳ', 'ບ້ານກອງລໍ', 'ບ້ານນາຫີນ'],
    },

    // 7. ແຂວງບໍລິຄຳໄຊ (7 ເມືອງຄົບ)
    'ແຂວງບໍລິຄຳໄຊ': {
      'ເມືອງປາກຊັນ': [
        'ບ້ານປາກຊັນ', 'ບ້ານໂພນໄຊ', 'ບ້ານສີວິໄລ', 'ບ້ານມີໄຊ', 'ບ້ານຫົວສວນ',
        'ບ້ານນາປ໊ອງ', 'ບ້ານສຸກສະຫວັນ', 'ບ້ານໂພນສະອາດ',
      ],
      'ເມືອງທ່າພະບາດ': ['ບ້ານທ່າບົກ', 'ບ້ານພະບາດ', 'ບ້ານປາກມັງ', 'ບ້ານນາຫວ້າ'],
      'ເມືອງປາກກະດິງ': ['ບ້ານປາກກະດິງ', 'ບ້ານໂພນຈະເລີນ', 'ບ້ານທ່ອງນ້ອຍ', 'ບ້ານນາம்பון'],
      'ເມືອງບໍລິຄັນ': ['ບ້ານບໍລິຄັນ', 'ບ້ານສີສະຫວາດ', 'ບ້ານນາໂພ'],
      'ເມືອງຄຳເກີດ': ['ບ້ານຫຼັກ 20', 'ບ້ານໂພນແພງ', 'ບ້ານນາເຫັດ', 'ບ້ານທ່ງແປ'],
      'ເມືອງວຽງທອງ': ['ບ້ານວຽງທອງ', 'ບ້ານמעלהທອງ', 'ບ້ານນາди'],
      'ເມືອງໄຊຈຳພອນ': ['ບ້ານໄຊຈຳພອນ', 'ບ້ານນາ תון', 'ບ້ານຫ້ວຍອໍ້'],
    },

    // 8. ແຂວງຊຽງຂວາງ (7 ເມືອງຄົບ)
    'ແຂວງຊຽງຂວາງ': {
      'ເມືອງແປກ (ໂພນສະຫວັນ)': [
        'ບ້ານໂພນສະຫວັນ', 'ບ້ານນາໝ່ອນ', 'ບ້ານໂພນງາມ', 'ບ້ານໂພນມີໄຊ', 'ບ້ານລີ່',
        'ບ້ານתוngຮັກ', 'ບ້ານໜອງເປັດ', 'ບ້ານໂພນສະອາດ',
      ],
      'ເມືອງຄຳ': ['ບ້ານເມືອງຄຳ', 'ບ້ານຈອມທອງ', 'ບ້ານນາבו', 'ບ້ານບໍ່ນ້ຳຮ້ອນ'],
      'ເມືອງໜອງແຮດ': ['ບ້ານໜອງແຮດ', 'ບ້ານמעלהແຮດ', 'ບ້ານນາຄຳ'],
      'ເມືອງຄູນ': ['ບ້ານເມືອງຄູນ', 'ບ້ານໂພນຂາມ', 'ບ້ານນາສັງ'],
      'ເມືອງໝອກໃໝ່': ['ບ້ານໝອກໃໝ່', 'ບ້ານນາ תון'],
      'ເມືອງພູກູດ': ['ບ້ານພູກູດ', 'ບ້ານເມືອງສຸຍ', 'ບ້ານນາຊາຍ'],
      'ເມືອງຜາໄຊ': ['ບ້ານຜາໄຊ', 'ບ້ານນາดี', 'ບ້ານໂພນໄຊ'],
    },

    // 9. ແຂວງອຸດົມໄຊ (7 ເມືອງຄົບ)
    'ແຂວງອຸດົມໄຊ': {
      'ເມືອງໄຊ': [
        'ບ້ານນາວາງ', 'ບ້ານຖິ່ນ', 'ບ້ານລ້ອງຍາ', 'ບ້ານວັງໄຮ', 'ບ້ານמעלהໄຊ',
        'ບ້ານດອນແກ້ວ', 'ບ້ານໂພນສະຫວັນ', 'ບ້ານຫ້ວຍມ້າ',
      ],
      'ເມືອງຫຼາ': ['ບ້ານເມືອງຫຼາ', 'ບ້ານປາກຫຼາ', 'ບ້ານນາຫອມ'],
      'ເມືອງນາໝໍ້': ['ບ້ານນາໝໍ້', 'ບ້ານນາທອງ', 'ບ້ານຫ້ວຍອອນ'],
      'ເມືອງງາ': ['ບ້ານເມືອງງາ', 'ບ້ານນາຄຳ', 'ບ້ານຫ້ວຍເຊັນ'],
      'ເມືອງແບງ': ['ບ້ານເມືອງແບງ', 'ບ້ານນາເມືອງ', 'ບ້ານໂພນໄຊ'],
      'ເມືອງຮຸນ': ['ບ້ານເມືອງຮຸນ', 'ບ້ານນາຊາຍ', 'ບ້ານดอนຄູນ', 'ບ້ານໂພນສະອາດ'],
      'ເມືອງປາກແບງ': ['ບ້ານປາກແບງ', 'ບ້ານດອນໄຊ', 'ບ້ານຫ້ວຍລໍ້'],
    },

    // 10. ແຂວງໄຊຍະບູລີ (11 ເມືອງຄົບ)
    'ແຂວງໄຊຍະບູລີ': {
      'ເມືອງໄຊຍະບູລີ': [
        'ບ້ານສີເມືອງ', 'ບ້ານນາໄຮ', 'ບ້ານທ່ານາ', 'ບ້ານໂພນສະຫວັນ', 'ບ້ານດອນງເງິນ',
        'ບ້ານמעלהທອງ', 'ບ້ານນາຕໍນ້ອຍ',
      ],
      'ເມືອງຄອບ': ['ບ້ານເມືອງຄອບ', 'ບ້ານປາກຄອບ', 'ບ້ານນາຄຳ'],
      'ເມືອງຫົງສາ': ['ບ້ານຫົງສາ', 'ບ້ານສີບຸນເຮືອງ', 'ບ້ານນາແກ່ນຄຳ', 'ບ້ານໂພນໄຊ'],
      'ເມືອງເງິນ': ['ບ້ານເມືອງເງິນ', 'ບ້ານຂອນ', 'ບ້ານນາבו'],
      'ເມືອງຊຽງຮ່ອນ': ['ບ້ານຊຽງຮ່ອນ', 'ບ້ານນາди', 'ບ້ານໂພນທອງ'],
      'ເມືອງພຽງ': ['ບ້ານເມືອງພຽງ', 'ບ້ານນາປຸ່ງ', 'ບ້ານໂພນສະອາດ'],
      'ເມືອງປາກລາຍ': ['ບ້ານປາກລາຍ', 'ບ້ານສີສະຫວ່າງ', 'ບ້ານນາສັກ', 'ບ້ານמעלהໄຊ'],
      'ເມືອງແກ່ນທ້າວ': ['ບ້ານແກ່ນທ້າວ', 'ບ້ານຈອມເພັດ', 'ບ້ານນາบอน'],
      'ເມືອງບໍ່ແຕນ': ['ບ້ານບໍ່ແຕນ', 'ບ້ານຕານຟ້າ', 'ບ້ານນາໝໍ້'],
      'ເມືອງທົ່ງມີໄຊ': ['ບ້ານທົ່ງມີໄຊ', 'ບ້ານນາຄູນ'],
      'ເມືອງໄຊສະຖານ': ['ບ້ານໄຊສະຖານ', 'ບ້ານພູສັນ'],
    },

    // 11. ແຂວງຫົວພັນ (10 ເມືອງຄົບ)
    'ແຂວງຫົວພັນ': {
      'ເມືອງຊຳເໜືອ': [
        'ບ້ານຊຳເໜືອ', 'ບ້ານພັນໄຊ', 'ບ້ານທາດເມືອງ', 'ບ້ານນາສະກາງ', 'ບ້ານໂພນໄຊ',
        'ບ້ານ미ໄຊ', 'ບ້ານמעלהທອງ',
      ],
      'ເມືອງຊຽງຄໍ້': ['ບ້ານຊຽງຄໍ້', 'ບ້ານນາຄຳ', 'ບ້ານສົບສານ'],
      'ເມືອງວຽງທອງ (ຫ້ວຍມ້າ)': ['ບ້ານຫ້ວຍມ້າ', 'ບ້ານນາ תון'],
      'ເມືອງວຽງໄຊ': ['ບ້ານວຽງໄຊ', 'ບ້ານນາແກວ', 'ບ້ານໂພນທອງ'],
      'ເມືອງຫົວເມືອງ': ['ບ້ານຫົວເມືອງ', 'ບ້ານນາבו'],
      'ເມືອງຊຳໃຕ້': ['ບ້ານຊຳໃຕ້', 'ບ້ານຜານາງ', 'ບ້ານໂພນສະອາດ'],
      'ເມືອງສົບເບົາ': ['ບ້ານສົບເບົາ', 'ບ້ານນາຫອມ'],
      'ເມືອງແອດ': ['ບ້ານເມືອງແອດ', 'ບ້ານນາຊາຍ'],
      'ເມືອງກວັນ': ['ບ້ານເມືອງກວັນ', 'ບ້ານນາดี'],
      'ເມືອງຊ່ອນ': ['ບ້ານເມືອງຊ່ອນ', 'ບ້ານໂພນງາມ'],
    },

    // 12. ແຂວງຜົ້ງສາລີ (7 ເມືອງຄົບ)
    'ແຂວງຜົ້ງສາລີ': {
      'ເມືອງຜົ້ງສາລີ': ['ບ້ານໂພນແກ້ວ', 'ບ້ານຈອມເມືອງ', 'ບ້ານສົມບູນ', 'ບ້ານໂພນໄຊ'],
      'ເມືອງໃໝ່': ['ບ້ານເມືອງໃໝ່', 'ບ້ານນາຄຳ'],
      'ເມືອງຂວາ': ['ບ້ານເມືອງຂວາ', 'ບ້ານສົບຮຸນ', 'ບ້ານທ່າמעלה'],
      'ເມືອງສຳພັນ': ['ບ້ານສຳພັນ', 'ບ້ານນາທອງ'],
      'ເມືອງບຸນເໜືອ': ['ບ້ານບຸນເໜືອ', 'ບ້ານໂພນສະອາດ', 'ບ້ານນາຍາງ'],
      'ເມືອງຍອດອູ': ['ບ້ານອູເໜືອ', 'ບ້ານອູໃຕ້'],
      'ເມືອງບຸນໃຕ້': ['ບ້ານບຸນໃຕ້', 'ບ້ານນາວາງ'],
    },

    // 13. ແຂວງຫຼວງນ້ຳທາ (5 ເມືອງຄົບ)
    'ແຂວງຫຼວງນ້ຳທາ': {
      'ເມືອງຫຼວງນ້ຳທາ': [
        'ບ້ານອຸດົມສິນ', 'ບ້ານໂພນໄຊ', 'ບ້ານດອນຄູນ', 'ບ້ານວຽງທອງ', 'ບ້ານນາລື',
        'ບ້ານໜອງບົວທອງ', 'ບ້ານບໍ່ເຕັນ',
      ],
      'ເມືອງສິງ': ['ບ້ານເມືອງສິງ', 'ບ້ານຊຽງໃຈ', 'ບ້ານນາຄຳ'],
      'ເມືອງລອງ': ['ບ້ານເມືອງລອງ', 'ບ້ານສີວິໄລ'],
      'ເມືອງວຽງພູຄາ': ['ບ້ານວຽງພູຄາ', 'ບ້ານນາ תון'],
      'ເມືອງນາແລ': ['ບ້ານນາແລ', 'ບ້ານສົບຍາງ'],
    },

    // 14. ແຂວງບໍ່ແກ້ວ (5 ເມືອງຄົບ)
    'ແຂວງບໍ່ແກ້ວ': {
      'ເມືອງຫ້ວຍຊາຍ': [
        'ບ້ານຫ້ວຍຊາຍເໜືອ', 'ບ້ານຫ້ວຍຊາຍໃຕ້', 'ບ້ານໃຫຍ່', 'ບ້ານປາກຮາວ',
        'ບ້ານມັງກອນ', 'ບ້ານຜາອຸດົມ',
      ],
      'ເມືອງຕົ້ນເຜິ້ງ': ['ບ້ານຕົ້ນເຜິ້ງ', 'ບ້ານສາມຫຼ່ຽມຄຳ', 'ບ້ານມອມ', 'ບ້ານດອນຊາວ'],
      'ເມືອງເມີງ': ['ບ້ານເມືອງເມີງ', 'ບ້ານນາຄຳ'],
      'ເມືອງຜາອຸດົມ': ['ບ້ານຜາອຸດົມ', 'ບ້ານນາທອງ'],
      'ເມືອງປາກທາ': ['ບ້ານປາກທາ', 'ບ້ານຫາດດອນ'],
    },

    // 15. ແຂວງໄຊສົມບູນ (5 ເມືອງຄົບ)
    'ແຂວງໄຊສົມບູນ': {
      'ເມືອງອະນຸວົງ': ['ບ້ານອະນຸວົງ', 'ບ້ານພູຫົວຊ້າງ', 'ບ້ານອອມ', 'ບ້ານໂພນໄຊ'],
      'ເມືອງລ້ອງແຈ້ງ': ['ບ້ານລ້ອງແຈ້ງ', 'ບ້ານນາຄຳ'],
      'ເມືອງທ່າໂທມ': ['ບ້ານທ່າໂທມ', 'ບ້ານນາ תון', 'ບ້ານປາກຍາງ'],
      'ເມືອງລ້ອງຊານ': ['ບ້ານລ້ອງຊານ', 'ບ້ານຫ້ວຍຊານ', 'ບ້ານໂພນງາມ'],
      'ເມືອງຮົ່ມ': ['ບ້ານເມືອງຮົ່ມ', 'ບ້ານຜາລະແວກ'],
    },

    // 16. ແຂວງສາລະວັນ (8 ເມືອງຄົບ)
    'ແຂວງສາລະວັນ': {
      'ເມືອງສາລະວັນ': [
        'ບ້ານນາເຫຼັກ', 'ບ້ານໂພນແກ້ວ', 'ບ້ານວັດກາງ', 'ບ້ານປາກເຊດໂດນ', 'ບ້ານໂພນທອງ',
      ],
      'ເມືອງຕາໂອ້ຍ': ['ບ້ານຕາໂອ້ຍ', 'ບ້ານນາຄຳ'],
      'ເມືອງຕຸ້ມລານ': ['ບ້ານຕຸ້ມລານ', 'ບ້ານໂພນງາມ'],
      'ເມືອງລະຄອນເພັງ': ['ບ້ານລະຄອນເພັງ', 'ບ້ານמעלהທອງ', 'ບ້ານນາແກ'],
      'ເມືອງວາປີ': ['ບ້ານວາປີ', 'ບ້ານນາди', 'ບ້ານໂນນສັງ'],
      'ເມືອງຄົງເຊໂດນ': ['ບ້ານຄົງເຊໂດນ', 'ບ້ານທ່າມ່ວງ', 'ບ້ານໂນນສະຫວັນ'],
      'ເມືອງເລົ່າງາມ': ['ບ້ານເລົ່າງາມ', 'ບ້ານຫ້ວຍເຫັດ', 'ບ້ານດົງ'],
      'ເມືອງສະໝ້ວຍ': ['ບ້ານສະໝ້ວຍ', 'ບ້ານອາຊິງ'],
    },

    // 17. ແຂວງເຊກອງ (4 ເມືອງຄົບ)
    'ແຂວງເຊກອງ': {
      'ເມືອງລະມາມ': [
        'ບ້ານໃໝ່ຫົວເມືອງ', 'ບ້ານໂພນ', 'ບ້ານນາວາ', 'ບ້ານໂນນມີໄຊ', 'ບ້ານປາກໂທນ',
      ],
      'ເມືອງກະລຶມ': ['ບ້ານກະລຶມ', 'ບ້ານນາຄຳ'],
      'ເມືອງດາກຈຶງ': ['ບ້ານດາກຈຶງ', 'ບ້ານດາກປາ'],
      'ເມືອງທ່າແຕງ': ['ບ້ານທ່າແຕງ', 'ບ້ານຫ້ວຍຊາຍ', 'ບ້ານໂພນສະອາດ'],
    },

    // 18. ແຂວງອັດຕະປື (5 ເມືອງຄົບ)
    'ແຂວງອັດຕະປື': {
      'ເມືອງສາມັກຄີໄຊ': [
        'ບ້ານຫຼັກເມືອງ', 'ບ້ານເຊກະໝານ', 'ບ້ານວັດຫຼວງ', 'ບ້ານເວີນຄຳ', 'ບ້ານໂພນໄຊ',
      ],
      'ເມືອງໄຊເສດຖາ (ອັດຕະປື)': ['ບ້ານໄຊເສດຖາ', 'ບ້ານຫາດຊາຍຂາວ', 'ບ້ານດອນ'],
      'ເມືອງສະໜາມໄຊ': ['ບ້ານສະໜາມໄຊ', 'ບ້ານຫີນລາດ', 'ບ້ານທ່າແສງຈັນ'],
      'ເມືອງຊານໄຊ': ['ບ້ານຊານໄຊ', 'ບ້ານຕາດເສນ'],
      'ເມືອງພູວົງ': ['ບ້ານພູວົງ', 'ບ້ານວົງສຳພັນ'],
    },
  };

  static List<String> get provinces => hierarchy.keys.toList();

  static List<String> districtsFor(String province) {
    return hierarchy[province]?.keys.toList() ?? [];
  }

  static List<String> villagesFor(String province, String district) {
    return hierarchy[province]?[district] ?? [];
  }
}

/// Interactive Dialog allowing users to easily pick Province (18 ແຂວງ), District (148 ເມືອງຄົບ),
/// Village (ບ້ານ + ພິມຄົ້ນຫາ ຫຼື ເພີ່ມບ້ານເອງໄດ້), and optional House/Lane note (ຮ່ອມ/ເຮືອນເລກທີ).
Future<String?> showLaoAddressPickerDialog({
  required BuildContext context,
  String? currentAddress,
}) async {
  final lang = context.read<AuthProvider>().language;
  String selectedProvince = 'ນະຄອນຫຼວງວຽງຈັນ';
  String selectedDistrict = 'ເມືອງໄຊເສດຖາ';
  String selectedVillage = 'ບ້ານໂພນສະອາດ';
  String villageFilter = '';
  final customVillageController = TextEditingController();
  final detailController = TextEditingController();

  // Attempt to pre-select if currentAddress matches any known province/district/village
  if (currentAddress != null && currentAddress.isNotEmpty) {
    for (final prov in LaoLocationData.provinces) {
      if (currentAddress.contains(prov) ||
          currentAddress.contains(AppStrings.locationName(lang, prov))) {
        selectedProvince = prov;
        final dists = LaoLocationData.districtsFor(prov);
        if (dists.isNotEmpty) {
          selectedDistrict = dists.first;
          for (final d in dists) {
            if (currentAddress.contains(d) ||
                currentAddress.contains(AppStrings.locationName(lang, d))) {
              selectedDistrict = d;
              break;
            }
          }
          final vils =
              LaoLocationData.villagesFor(selectedProvince, selectedDistrict);
          if (vils.isNotEmpty) {
            selectedVillage = vils.first;
            for (final v in vils) {
              if (currentAddress.contains(v) ||
                  currentAddress.contains(AppStrings.locationName(lang, v))) {
                selectedVillage = v;
                break;
              }
            }
          }
        }
        break;
      }
    }
  }

  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final districts = LaoLocationData.districtsFor(selectedProvince);
        if (!districts.contains(selectedDistrict) && districts.isNotEmpty) {
          selectedDistrict = districts.first;
        }
        final allVillages =
            LaoLocationData.villagesFor(selectedProvince, selectedDistrict);
        if (customVillageController.text.trim().isEmpty &&
            !allVillages.contains(selectedVillage) &&
            allVillages.isNotEmpty) {
          selectedVillage = allVillages.first;
        }

        final filteredVillages = villageFilter.trim().isEmpty
            ? allVillages
            : allVillages
                .where((v) =>
                    v.toLowerCase().contains(villageFilter.trim().toLowerCase()) ||
                    AppStrings.locationName(lang, v)
                        .toLowerCase()
                        .contains(villageFilter.trim().toLowerCase()))
                .toList();

        final customVil = customVillageController.text.trim();
        final activeVillage = customVil.isNotEmpty
            ? (customVil.startsWith('ບ້ານ') ||
                    customVil.toLowerCase().startsWith('ban') ||
                    customVil.startsWith('บ้าน')
                ? customVil
                : 'ບ້ານ$customVil')
            : selectedVillage;

        final extra = detailController.text.trim();
        final fullPreviewRaw = [
          activeVillage,
          if (extra.isNotEmpty) extra,
          selectedDistrict,
          selectedProvince,
        ].join(', ');
        final fullPreview = AppStrings.locationName(lang, fullPreviewRaw);

        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.place_rounded,
                  color: AppTheme.primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ເລືອກສະຖານທີ່ບໍລິການ (18 ແຂວງ • 148 ເມືອງ • ບ້ານ)',
                        th: 'เลือกสถานที่บริการ (18 แขวง • 148 เมือง • บ้าน)',
                        en: 'Select Service Location (18 Provinces • 148 Districts • Village)',
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ຄົບທຸກແຂວງ ແລະ ທຸກເມືອງທົ່ວປະເທດລາວ ພ້ອມພິມຊື່ບ້ານເພີ່ມເຕີມໄດ້',
                        th: 'ครบทุกแขวงและทุกเมืองทั่วประเทศลาว พร้อมพิมพ์ชื่อบ้านเพิ่มเติมได้',
                        en: 'All provinces and districts in Laos, or type your custom village name',
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live Selected Address Preview Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.primaryColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppTheme.primaryColor,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            fullPreview,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Step 1: Province (18 ແຂວງ)
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: '1. ເລືອກແຂວງ (18 ແຂວງທົ່ວປະເທດ):',
                      th: '1. เลือกแขวง (18 แขวงทั่วประเทศ):',
                      en: '1. Select Province (18 Provinces):',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedProvince,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(
                        Icons.map_outlined,
                        color: AppTheme.primaryColor,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: LaoLocationData.provinces.map((prov) {
                      final distCount =
                          LaoLocationData.districtsFor(prov).length;
                      return DropdownMenuItem(
                        value: prov,
                        child: Text(
                          '${AppStrings.locationName(lang, prov)} ($distCount ${AppStrings.tr(lang, lo: 'ເມືອງ', th: 'เมือง', en: 'districts')})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() {
                          selectedProvince = val;
                          final newDists = LaoLocationData.districtsFor(val);
                          if (newDists.isNotEmpty) {
                            selectedDistrict = newDists.first;
                            final newVils = LaoLocationData.villagesFor(
                                val, selectedDistrict);
                            if (newVils.isNotEmpty) {
                              selectedVillage = newVils.first;
                            }
                          }
                          customVillageController.clear();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // Step 2: District (ເມືອງທັງໝົດໃນແຂວງນັ້ນ)
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: '2. ເລືອກເມືອງ ໃນ$selectedProvince (ຄົບທັງ ${districts.length} ເມືອງ):',
                      th: '2. เลือกเมือง ใน${AppStrings.locationName(lang, selectedProvince)} (${districts.length} เมือง):',
                      en: '2. Select District in ${AppStrings.locationName(lang, selectedProvince)} (${districts.length} districts):',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: districts.map((dist) {
                      final isSelected = selectedDistrict == dist;
                      return ChoiceChip(
                        avatar: Icon(
                          Icons.location_city_rounded,
                          size: 15,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.primaryColor,
                        ),
                        label: Text(
                          AppStrings.locationName(lang, dist),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryColor,
                        showCheckmark: false,
                        onSelected: (_) {
                          setModalState(() {
                            selectedDistrict = dist;
                            final newVils = LaoLocationData.villagesFor(
                                selectedProvince, dist);
                            if (newVils.isNotEmpty) {
                              selectedVillage = newVils.first;
                            }
                            customVillageController.clear();
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Step 3: Village (ບ້ານ + ຊ່ອງພິມຊື່ບ້ານເອງຖ້າບໍ່ຢູ່ໃນລາຍຊື່)
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: '3. ເລືອກບ້ານ ໃນ$selectedDistrict (${allVillages.length} ບ້ານແນະນຳ ຫຼື ພິມຊື່ບ້ານເອງ):',
                      th: '3. เลือกบ้าน ใน${AppStrings.locationName(lang, selectedDistrict)} (${allVillages.length} บ้านแนะนำ หรือ พิมพ์เอง):',
                      en: '3. Select Village in ${AppStrings.locationName(lang, selectedDistrict)} (${allVillages.length} villages or type custom):',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: filteredVillages.map((vil) {
                      final isSelected =
                          customVil.isEmpty && selectedVillage == vil;
                      return ChoiceChip(
                        avatar: Icon(
                          Icons.home_outlined,
                          size: 15,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.successColor,
                        ),
                        label: Text(
                          AppStrings.locationName(lang, vil),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppTheme.successColor,
                        showCheckmark: false,
                        onSelected: (_) {
                          setModalState(() {
                            selectedVillage = vil;
                            customVillageController.clear();
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: customVillageController,
                    onChanged: (val) {
                      setModalState(() {
                        villageFilter = val;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: AppStrings.tr(
                        lang,
                        lo: 'ຫຼື ພິມຊື່ບ້ານຂອງທ່ານໂດຍກົງ (ຖ້າບໍ່ມີໃນປຸ່ມຂ້າງເທິງ)',
                        th: 'หรือ พิมพ์ชื่อบ้านของท่านโดยตรง (ถ้าไม่มีในปุ่มด้านบน)',
                        en: 'Or type your village name directly (if not listed above)',
                      ),
                      hintText: AppStrings.tr(
                        lang,
                        lo: 'ເຊັ່ນ: ບ້ານນາໄຊ, ບ້ານໂພນທອງ...',
                        th: 'เช่น: บ้านนาไซ, บ้านโพนทอง...',
                        en: 'e.g., Ban Naxay, Ban Phonthong...',
                      ),
                      prefixIcon: const Icon(
                        Icons.add_home_work_outlined,
                        color: AppTheme.successColor,
                      ),
                      suffixIcon: customVillageController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                setModalState(() {
                                  customVillageController.clear();
                                  villageFilter = '';
                                });
                              },
                              icon: const Icon(Icons.clear_rounded),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Step 4: Optional House No / Lane / Landmark
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: '4. ລາຍລະອຽດເພີ່ມເຕີມ (ຮ່ອມ / ເຮືອນເລກທີ / ຈຸດສັງເກດ):',
                      th: '4. รายละเอียดเพิ่มเติม (ซอย / บ้านเลขที่ / จุดสังเกต):',
                      en: '4. Additional Details (Lane / House No. / Landmark):',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: detailController,
                    onChanged: (_) => setModalState(() {}),
                    decoration: InputDecoration(
                      hintText: AppStrings.tr(
                        lang,
                        lo: 'ເຊັ່ນ: ຮ່ອມ 4, ເຮືອນເລກທີ 128, ໃກ້ໂຮງຮຽນ...',
                        th: 'เช่น: ซอย 4, บ้านเลขที่ 128, ใกล้โรงเรียน...',
                        en: 'e.g., Lane 4, House #128, near school...',
                      ),
                      prefixIcon: const Icon(Icons.edit_road_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                AppStrings.tr(lang, lo: 'ຍົກເລີກ', th: 'ยกเลิก', en: 'Cancel'),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(ctx).pop(fullPreview),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ໃຊ້ທີ່ຢູ່ນີ້',
                  th: 'ใช้ที่อยู่นี้',
                  en: 'Use This Address',
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
