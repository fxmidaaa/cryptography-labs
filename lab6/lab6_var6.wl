(* Lab 6, student 6. Evaluate this file in a single Wolfram input cell. *)

(* Both tasks use the recovered plaintext from section 5 of Lab 2.
   Two LF characters separate paragraphs. There is no final newline. *)
message = StringRiffle[{
  "Modern Western cryptology emerged directly from the flowering of modern diplomacy. The ambassadors' reports were sometimes opened and read, and, if necessary, crypt-analyzed. By the end of the century, cryptology had become important enough for most states to keep full-time cipher secretaries occupied in making up new keys, enciphering and deciphering messages, and solving intercepted dispatches. Sometimes the cryptanalysts were separate from the cipher secretaries and were called in only when needed.",
  "Perhaps the most elaborate organization was Venice's. It fell under the immediate control of the Council of Ten, the powerful and mysterious body that ruled the republic largely through its efficient secret police.",
  "Venice owed her preeminence largely to Giovanni Soro, who was perhaps the West's first great cryptanalyst. Soro, appointed cipher secretary in 1506, enjoyed remarkable success in solving the ciphers of numerous principalities.",
  "His solution of a dispatch of Mark Anthony Coloana, chief of the army of the Holy Roman Emperor Maximilian I, requesting 20,000 ducats or the presence of the emperor with the army, gave an insight into Colonna's problems. So great was Soro's fame that other courts sharpened their ciphers, and as early as 1510 the papal curia was sending him ciphers that no one in Rome could solve. But Venice had no monopoly.",
  "In 1589, Henry of Navarre, who was destined to become the most popular king in the history of France (he coined the slogan \"A chicken in every peasant's pot every Sunday\"), ascended to the throne as Henry IV and found himself embroiled still more fiercely in his bitter contest with the Holy League, a Catholic faction that refused to concede that a Protestant could wear the crown. The League, headed by the Duke of Mayenne, held Paris and all the other large cities of France, and was receiving large transfusions of men and money from Philip of Spain.",
  "Henry was tightly hemmed in, and it was at this juncture that some correspondence between Philip and two of his liaison officers, Commander Juan de Moreo and Ambassador Manosse, fell into Henry's hands.",
  "It was in cipher, but he had in his government at the time one Francois Viete, the seigneur de la Bigotiere, a 49-year-old lawyer from Poitou who had risen to become counselor of the parlement, or court of justice, of Tours and a privy counselor to Henry.",
  "Viete had for years amused himself with mathematics as a hobby - \"Never was a man more born for mathematics,\" said Tallement des Reaux. As the man who first used letters for quantities in algebra, giving that study its characteristic look, Viete is today remembered as the Father of Algebra.",
  "A year before, he had solved a Spanish dispatch addressed to Alessandro Farnese, the Duke of Parma, who headed the Spanish forces of the League. Henry turned the new intercepts over to him to see if Viete could repeat his success."
}, "\n\n"];
messageBytes = ToCharacterCode[message, "UTF8"];
sha1Digest = Hash[ByteArray[messageBytes], "SHA1"];

(* MD6-512, unkeyed tree mode, 168 rounds.
   Rivest et al., The MD6 Hash Function, sections 2.4 and 2.5.
   https://people.csail.mit.edu/rivest/pubs/RABCx08.pdf *)
md6Compress[block_List, level_Integer, index_Integer, padding_Integer, root_Integer] :=
 Module[{constants, rightShifts, leftShifts, rounds = 168, mask = 2^64 - 1,
   node, control, state, roundConstant = 16^^0123456789abcdef, word, position},
  constants = {
   16^^7311c2812425cfa0, 16^^6432286434aac8e7, 16^^b60450e9ef68b7c1,
   16^^e8fb23908d9f06f1, 16^^dd2e76cba691e5bf, 16^^0cd0d63b2c30bc41,
   16^^1f8ccf6823058f8a, 16^^54e5ed5b88e3775d, 16^^4ad12aae0a6d6031,
   16^^3e7f16bb88222e0d, 16^^8af8671d3fb50c2c, 16^^995ad1178bd25c31,
   16^^c878c1dd04c4b633, 16^^3b72066c7a1552ac, 16^^0d6f3522631effcb
  };
  rightShifts = {10, 5, 13, 10, 11, 12, 2, 7, 14, 15, 7, 13, 11, 7, 6, 12};
  leftShifts = {11, 24, 9, 16, 15, 9, 27, 15, 6, 2, 29, 8, 15, 5, 31, 9};
  node = level*2^56 + index;
  control = rounds*2^48 + 64*2^40 + root*2^36 + padding*2^20 + 512;
  state = Join[constants, ConstantArray[0, 8], {node, control},
    Map[FromDigits[#, 256] &, Partition[block, 8]], ConstantArray[0, 16*rounds]];
  Do[
   Do[
    position = 89 + 16*(round - 1) + step;
    word = BitXor[roundConstant, state[[position - 89]], state[[position - 17]],
      BitAnd[state[[position - 18]], state[[position - 21]]],
      BitAnd[state[[position - 31]], state[[position - 67]]]];
    word = BitXor[word, BitShiftRight[word, rightShifts[[step]]]];
    state[[position]] = BitAnd[mask, BitXor[word, BitShiftLeft[word, leftShifts[[step]]]]],
    {step, 16}];
   roundConstant = BitAnd[mask, BitXor[
     BitOr[BitShiftLeft[roundConstant, 1], BitShiftRight[roundConstant, 63]],
     BitAnd[roundConstant, First[constants]]]],
   {round, rounds}];
  Flatten[Map[IntegerDigits[#, 256, 8] &, Take[state, -16]]]
 ];

md6DigestFor[bytes_List] := Block[{$IterationLimit = Infinity},
 Module[{data = bytes, level = 1, root = 0, blocks, padding},
  While[root == 0,
   padding = If[data === {}, 512, Mod[-Length[data], 512]];
   blocks = Partition[PadRight[data, Length[data] + padding], 512];
   root = Boole[Length[blocks] == 1];
   data = Flatten[Table[
     md6Compress[blocks[[index]], level, index - 1,
      If[index == Length[blocks], 8*padding, 0], root],
     {index, Length[blocks]}]];
   level++;
  ];
  FromDigits[Take[data, -64], 256]
 ]];

md6Digest = md6DigestFor[messageBytes];

(* Check both hashes against independent calculations on the Lab 2 bytes. *)
If[sha1Digest =!= 16^^dbcc62b14a2d599392ca5fdf2c965e575b4f3c59 ||
   md6Digest =!= 16^^e091f4688451aa117583b0ab16adf7cd44f837c83fa5ee78c50ef290c650cc85fca5e870702a331804b8112c11bcd54e22481a30818c0e1ec382f09363ba0dd9,
 Print["Digest check failed. Check that the full input was pasted accurately."];
 Abort[]
];

(* Task 2. RSA key generation, signature, and verification. *)
rsaE = 65537;
(* The lower bound ensures that the product has 3072 bits. *)
rsaPrimeRange = {3*2^1534, 2^1536 - 1};
rsaP = RandomPrime[rsaPrimeRange];
rsaQ = RandomPrime[rsaPrimeRange];
rsaPhi = (rsaP - 1)*(rsaQ - 1);
While[rsaP == rsaQ || GCD[rsaE, rsaPhi] != 1,
 rsaP = RandomPrime[rsaPrimeRange];
 rsaQ = RandomPrime[rsaPrimeRange];
 rsaPhi = (rsaP - 1)*(rsaQ - 1);
];
rsaN = rsaP*rsaQ;
rsaD = PowerMod[rsaE, -1, rsaPhi];
rsaSignature = PowerMod[sha1Digest, rsaD, rsaN];
rsaRecoveredDigest = PowerMod[rsaSignature, rsaE, rsaN];
rsaVerified = rsaRecoveredDigest === sha1Digest;

(* Task 3. ElGamal with the 2048-bit p and g = 2 supplied in the brief. *)
elgamalP = FromDigits[StringJoin[
 "323170060713110073001535134778251633624880571334890751745884",
 "341392698068341362100027920563626401646854585563579353308169",
 "288290230805734726252735547424612457410262025279165729728627",
 "063003252634282131457669314142236542209411113486299916574782",
 "680342305530863490506355577122191878903327295696961297438562",
 "417412362372251973464026918557977679768230146253979330580152",
 "268587307611975324364674758554607150438968449403661304976978",
 "128542959586595975670512838521327844685229255045682728791137",
 "200989318739591433741758378260002780349731985520606075332341",
 "226032546840881200311059074842810039949669561196969562486290",
 "32338072839127039"
]];
elgamalG = 2;
elgamalOrder = elgamalP - 1;
elgamalPrivate = RandomInteger[{2, elgamalP - 2}];
elgamalPublic = PowerMod[elgamalG, elgamalPrivate, elgamalP];

elgamalS = 0;
While[elgamalS == 0,
 elgamalNonce = RandomInteger[{2, elgamalP - 2}];
 If[GCD[elgamalNonce, elgamalOrder] == 1,
  elgamalR = PowerMod[elgamalG, elgamalNonce, elgamalP];
  elgamalS = Mod[(md6Digest - elgamalPrivate*elgamalR)*
    PowerMod[elgamalNonce, -1, elgamalOrder], elgamalOrder];
 ];
];

elgamalLeft = PowerMod[elgamalG, md6Digest, elgamalP];
elgamalRight = Mod[PowerMod[elgamalPublic, elgamalR, elgamalP]*
   PowerMod[elgamalR, elgamalS, elgamalP], elgamalP];
elgamalVerified = 1 <= elgamalR < elgamalP &&
  1 <= elgamalS < elgamalOrder && elgamalLeft === elgamalRight;

lab6Results = <|
 "Student number" -> 6,
 "Hash list index" -> Mod[6, 24] + 1,
 "Message bytes" -> Length[messageBytes],
 "SHA-1 decimal" -> sha1Digest,
 "RSA modulus bits" -> IntegerLength[rsaN, 2],
 "RSA signature valid" -> rsaVerified,
 "MD6-512 decimal" -> md6Digest,
 "ElGamal prime bits" -> IntegerLength[elgamalP, 2],
 "ElGamal signature valid" -> elgamalVerified
|>;
lab6Results
