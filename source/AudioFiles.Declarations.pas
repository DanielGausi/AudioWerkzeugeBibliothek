{
    -----------------------------------
    Audio Werkzeuge Bibliothek
    -----------------------------------
    (c) 2012-2024, Daniel Gaussmann
              Website : www.gausi.de
              EMail   : mail@gausi.de
    -----------------------------------

    Unit AudioFiles.Declarations

    * Some basic Declarations and Functions
}

unit AudioFiles.Declarations;

interface

{$I config.inc}


uses
  {$IFDEF USE_UNIT_SCOPES}
  System.Classes, System.SysUtils, Winapi.Windows
  {$ELSE}
  Classes, SysUtils, Windows
  {$ENDIF}
  {$IFDEF USE_TNT_COMPOS}, TntSysUtils, TntClasses{$ENDIF}
  ;

const
    APE_PREAMBLE = 'APETAGEX';
    ID3V1_PREAMBLE = 'TAG';

type
    {$IFNDEF UNICODE}
        UnicodeString = WideString;
    {$ENDIF}

    {$IFDEF USE_TNT_COMPOS}
      TAudioFileStream = TTNTFileStream;
    {$ELSE}
      TAudioFileStream = TFileStream;
    {$ENDIF}


    TBuffer = Array of byte;
    String4  = String[4];
    String30 =  String[30];

    TMetaTag = (mt_Existing, mt_ID3v1, mt_ID3v2, mt_APE);
    TMetaTagSet = set of TMetaTag;

     // Structure of ID3v1Tags in the file
    TID3v1Structure = record
      ID: array[1..3] of AnsiChar;         //  3
      Title: Array [1..30] of AnsiChar;    // 30
      Artist: Array [1..30] of AnsiChar;   // 30
      Album: Array [1..30] of AnsiChar;    // 30
      Year: array [1..4] of AnsiChar;      //  4
      Comment: Array [1..30] of AnsiChar;  // 30
      Genre: Byte;                         //  1 = 128 Bytes total
    end;

    TApeHeader = record
        Preamble: Array[1..8] of AnsiChar; // 8
        Version: DWord;                    // 4
        Size: DWord;                       // 4
        ItemCount: DWord;                  // 4
        Flags: DWord;                      // 4
        Reserved: Array[1..8] of Byte;     // 8 = 32 Bytes total
    end;

    TCombinedFooterTag = record
        ApeFooter: TApeHeader;             //  32
        ID3Tag: TID3v1Structure;           // 128 = 160 Bytes total
    end;

    PApeHeader = ^TApeHeader;

    TAudioFileType =
        ( at_Invalid, at_Mp3, at_Ogg, at_Flac, at_Opus, at_M4A,at_Monkey, at_WavPack,
          at_MusePack, at_OptimFrog, at_TrueAudio, at_Wma, at_Wav,
          at_AbstractApe, at_AbstractVorbis );

const
    cAudioFileType: Array[TAudioFileType] of String =
          ( 'Invalid Audiofile',
            'MPEG Audio',
            'Ogg/Vorbis',
            'Free Lossless Audio Codec',
            'Opus',
            'MPEG-4',
            'Monkey''s Audio',
            'WavPack',
            'Musepack',
            'OptimFROG',
            'The True Audio',
            'Windows Media Audio',
            'RIFF WAVE',
            'APE (abstract)',
            'Vorbis (abstract)');

type
    // Picturetypes: See e.g. https://id3.org/d3v2.3.0  or https://xiph.org/flac/format.html#metadata_block_picture
    TPictureType =
        ( ptOther, ptIcon32, ptOtherIcon, ptFrontCover, ptBackCover, ptLeaflet,
          ptMedia, ptLeadArtist, ptArtist, ptConductor, ptBand, ptComposer, ptLyricist,
          ptStudio, ptRecording, ptPerformance, ptScreenCapture, ptBrightColoredFish,
          ptIllustration, ptBandLogo, ptPublisherLogo);

    // tePictureKeyProperty: Used for SetPicture() to determine which existing Picture tag should be replaced
    //tePictureKeyProperty =
    //  (pkpNone, pkpPictureType, pkpDescription);

    teSetPictureMode = (spmSet, spmAddUniqueByType, spmAdd);

type
  teAWBExceptions = (
    awbeNone,
    awbeDataSizeTooLarge,
    awbeDataSizeNegative
  );

  EAWBException = class(Exception)
    public
      constructor Create(const aType: teAWBExceptions);
  end;

const
    TAWBExceptionMessages: Array[teAWBExceptions] of string =
      ( 'Ok',
        'Malformed meta data: Data size specified is too large.',
        'Malformed meta data: Data size specified is negative.'
      );

const
    cPictureTypes: Array[TPictureType] of string =
          (	'Other',
            '32x32 pixels file icon (PNG only)',
            'Other file icon',
            'Cover (front)',
            'Cover (back)',
            'Leaflet page',
            'Media (e.g. lable side of CD)',
            'Lead artist/lead performer/soloist',
            'Artist/performer',
            'Conductor',
            'Band/Orchestra',
            'Composer',
            'Lyricist/text writer',
            'Recording Location',
            'During recording',
            'During performance',
            'Movie/video screen capture',
            'A bright coloured fish',
            'Illustration',
            'Band/artist logotype',
            'Publisher/Studio logotype' );

type

    TAudioError = (
          // general errors with file handling
          FileErr_None,
          FileErr_Invalid, // Invalid file in general.
          FileErr_Malicious, // Possibly maliciously manipulated
          FileErr_Unknown, // "unexpected exception", something odd went wrong
          FileErr_NoFile,
          FileErr_FileCreate,
          FileErr_FileOpenR,
          FileErr_FileOpenRW,
          FileErr_ReadOnly,
          FileErr_StreamRead,
          FileErr_StreamWrite,
          // Backup while rewriting files
          FileErr_BackupFailed,
          FileErr_DeleteBackupFailed,
          // general restrictions
          TagErr_WritingNotSupported,
          TagErr_RemovingNotSupported,
          // MP3
          MP3ERR_Invalid_Header,
          Mp3ERR_Compression,
          Mp3ERR_Unclassified,
          MP3ERR_NoMpegFrame,
          // OggContainer (general)
          OggErr_InvalidPageHeader,
          OggErr_InvalidPage,
          OggErr_InvalidPacket,
          // OggVorbis, Opus
          OVErr_InvalidHeader,
          OVErr_InvalidComment,
          // FlacFiles
          FlacErr_InvalidFlacFile,
          FlacErr_MetaDataTooLarge,
          // ApeFiles
          ApeErr_InvalidApeFile,
          ApeErr_InvalidTag,
          // M4a Files
          M4AErr_64BitNotSupported,
          M4aErr_Invalid_TopLevelAtom,
          M4aErr_Invalid_UDTA,
          M4aErr_Invalid_METAVersion,
          M4aErr_Invalid_MDHD,
          M4aErr_Invalid_STSD,
          M4aErr_Invalid_STCO,
          M4aErr_Invalid_STBL,
          M4aErr_Invalid_TRAK,
          M4aErr_Invalid_MDIA,
          M4aErr_Invalid_MINF,
          M4aErr_Invalid_MOOV,
          M4aErr_Invalid_DuplicateUDTA,
          M4aErr_Invalid_DuplicateTRAK,
          //
          FileErr_NotSupportedFileType
          );

const
      cAudioError: Array[TAudioError] of String = (
              'No Error',                                       // FileErr_None,
              'Invalid file',                                   // FileErr_Invalid
              'Invalid File (maliciously manipulated?)',        // FileErr_Malicious
              'Unexpected error',                               // FileErr_Unknown
              'File not found',                                 // FileErr_NoFile,
              'FileCreate failed.',                             // FileErr_FileCreate,
              'Could not read from file',                       // FileErr_FileOpenR,
              'Could not write into file',                      // FileErr_FileOpenRW,
              'File is read-only',                              // FileErr_ReadOnly,
              'Reading from stream failed (not enough data)',   // FileErr_StreamRead,
              'Writing to stream failed',                       // FileErr_StreamWrite,
              'Backup failed',                                  // FileErr_BackupFailed,
              'Delete Backup failed',                           // FileErr_DeleteBackupFailed,
              'No write support. The file format is read only', // TagErr_WritingNotSupported,
              'Removal of metadata is not allowed',             // TagErr_RemovingNotSupported,
              // Mp3, ID3
              'Invalid header for ID3v2-Tag',            // MP3ERR_Invalid_Header,
              'Compressed ID3-Tag found',                // Mp3ERR_Compression,
              'Unknown ID3-Error',                       // Mp3ERR_Unclassified,
              'Invalid MP3-File: No audioframe found',   // MP3ERR_NoMpegFrame,
              // Ogg, Opus, Vorbis
              'Ogg container: Invalid page header',    // OggErr_InvalidPageHeader,
              'Ogg container: Invalid page',           // OggErr_InvalidPage,
              'Ogg container: Invalid packet',         // OggErr_InvalidPacket,
              'Ogg/Opus: Invalid Header',              // OVErr_InvalidHeader
              'Ogg/Opus: Invalid Vorbis Comment ',     // OVErr_InvalidComment,
               // Flac
              'Invalid Flac-File',                     // FlacErr_InvalidFlacFile,
              'Metadata-Block exceeds maximum size',   // FlacErr_MetaDataTooLarge,
               // ApeFiles
               'Invalid Apev2 file',                   // ApeErr_InvalidApeFile,
               'Invalid Apev2Tag',                     // ApeErr_InvalidTag,
               // M4a Files
               'M4A: 64Bit not supported',         // M4AErr_64BitNotSupported,
               'M4A: Invalid TopLevelAtom',        // M4aErr_Invalid_TopLevelAtom,
               'M4A: Invalid UDTA',                // M4aErr_Invalid_UDTA,
               'M4A: Invalid METAVersion',         // M4aErr_Invalid_METAVersion,
               'M4A: Invalid MDHD',                // M4aErr_Invalid_MDHD,
               'M4A: Invalid STSD',                // M4aErr_Invalid_STSD,
               'M4A: Invalid STCO',                // M4aErr_Invalid_STCO,
               'M4A: Invalid STBL',                // M4aErr_Invalid_STBL,
               'M4A: Invalid TRAK',                // M4aErr_Invalid_TRAK,
               'M4A: Invalid MDIA',                // M4aErr_Invalid_MDIA,
               'M4A: Invalid MINF',                // M4aErr_Invalid_MINF,
               'M4A: Invalid MOOV',                // M4aErr_Invalid_MOOV,
               'M4A: Invalid Duplicate UDTA',      // M4aErr_Invalid_DuplicateUDTA,
               'M4A: Invalid Duplicate TRAK',      // M4aErr_Invalid_DuplicateTRAK,
               // (for dummy files)
               'File type not supported'           // FileErr_NotSupportedFileType
               );

    function AudioFileExists(aString: UnicodeString):boolean;
    function AudioExtractFileDrive(aString: UnicodeString): UnicodeString;
    function ConvertUTF8ToString(aUTF8String: UTF8String): UnicodeString;
    function ConvertStringToUTF8(aString: UnicodeString): UTF8String;

    function IsValidID3Tag(aID3v1tag: TID3v1Structure): Boolean;

    procedure SetStreamEnd(aStream: TStream);
    function GetTempFile: String;
    function GetBackupFilename(aFilename: String): String;
    procedure AddZeroPadding(Target: TStream; Count: Integer);

    function GetImageInfo(Source: TStream; out Width, Height, ColorDepth, NumberOfColors: Cardinal): Boolean;

implementation

function ConvertUTF8ToString(aUTF8String: UTF8String): UnicodeString;
begin
    {$IFDEF UNICODE}
        result := UnicodeString(aUTF8String);
    {$ELSE}
        result := Utf8Decode(aUTF8String);
    {$ENDIF}
end;

function ConvertStringToUTF8(aString: UnicodeString): UTF8String;
begin
    {$IFDEF UNICODE}
        result := UTF8String(aString);
    {$ELSE}
        result := Utf8Encode(aString);
    {$ENDIF}
end;

function AudioFileExists(aString: UnicodeString):boolean;
begin
    {$IFDEF USE_TNT_COMPOS}
        result := WideFileExists(aString);
    {$ELSE}
        result := FileExists(aString);
    {$ENDIF}
end;

function AudioExtractFileDrive(aString: UnicodeString): UnicodeString;
begin
    {$IFDEF USE_TNT_COMPOS}
        result := WideExtractFileDrive(aString);
    {$ELSE}
        result := ExtractFileDrive(aString);
    {$ENDIF}
end;

procedure SetStreamEnd(aStream: TStream);
begin
  if aStream is THandleStream then
    SetEndOfFile((aStream as THandleStream).Handle)
  else
    if aStream is TMemoryStream then
      TMemoryStream(aStream).SetSize(aStream.Position);
end;

procedure AddZeroPadding(Target: TStream; Count: Integer);
var
  Buffer: Array of Byte;
begin
  if Count > 0 then begin
    SetLength(Buffer, Count);
    FillChar(Buffer[0], Length(Buffer), 0);
    Target.Write(Buffer[0], Length(Buffer));
  end;
end;


//--------------------------------------------------------------------
// Get a temporary filename
//--------------------------------------------------------------------
function GetTempFile: String;
var
  Path: String;
  i: Integer;
begin
  SetLength(Path, 256);
  FillChar(PChar(Path)^, 256 * sizeOf(Char), 0);
  GetTempPath(256, PChar(Path));
  Path := Trim(Path);
  if Path[Length(Path)] <> '\' then
    Path := Path + '\';
  i := 0;
  repeat
    result := Path + 'TagTemp.t' + IntToHex(i, 2);
    inc(i);
  until not FileExists(result);
end;

function GetBackupFilename(aFilename: String): String;
var
  i: Integer;
begin
  i := 0;
  result := ChangefileExt(aFilename, '.~');
  if FileExists(result) then
    repeat
      result := ChangefileExt(aFilename, '.~' + IntToStr(i));
      inc(i);
    until not FileExists(result)
end;


function IsValidID3Tag(aID3v1tag: TID3v1Structure): Boolean;
var p: Pointer;
    hiddenApeFooter: TApeHeader;
begin
    p := @aID3v1Tag.Year[4];
    hiddenApeFooter := PApeHeader(p)^ ;

    result := (aID3v1Tag.ID = ID3V1_PREAMBLE)
          and (hiddenApeFooter.Preamble <> APE_PREAMBLE);
end;

{
  GetImageInfo:
  - Get Height, Width and ColorDepth from file header
  - Supported image formats:
    jpg, png, bmp
  - NumberOfColors is (for now) ignored
  (Written by ChatGPT)
}
function GetImageInfo(Source: TStream; out Width, Height, ColorDepth, NumberOfColors: Cardinal): Boolean;
var
  OldPosition: Int64;
  Signature: array[0..7] of Byte;
  W, H, D: Cardinal;

  function ReadByte: Byte;
  begin
    Source.ReadBuffer(Result, SizeOf(Result));
  end;

  function ReadUInt16BE: Word;
  begin
    Result := Word(ReadByte) shl 8;
    Result := Result or ReadByte;
  end;

  function ReadUInt32BE: Cardinal;
  begin
    Result := Cardinal(ReadUInt16BE) shl 16;
    Result := Result or ReadUInt16BE;
  end;

  function ReadUInt16LE: Word;
  begin
    Source.ReadBuffer(Result, SizeOf(Result));
  end;

  function ReadUInt32LE: Cardinal;
  begin
    Source.ReadBuffer(Result, SizeOf(Result));
  end;

  function ReadInt32LE: Integer;
  begin
    Source.ReadBuffer(Result, SizeOf(Result));
  end;

  function SkipBytes(Count: Int64): Boolean;
  begin
    Result := (Count >= 0)
          and (Count <= Source.Size - Source.Position);
    if Result then
      Source.Seek(Count, soCurrent);
  end;


  // ----------------------------------------------------------
  // PNG
  // ----------------------------------------------------------

  function ReadPNG: Boolean;
  var
    BitDepth, ColorType: Byte;
  begin
    Result := False;
    // IHDR: Chunk length and chunk type
    Source.Position := OldPosition + 8;

    if ReadUInt32BE <> 13 then Exit;
    if ReadUInt32BE <> $49484452 then Exit; // 'IHDR'

    W := ReadUInt32BE;
    H := ReadUInt32BE;
    BitDepth  := ReadByte;
    ColorType := ReadByte;
    case ColorType of
      0: D := BitDepth;     // Grayscale
      2: D := BitDepth * 3; // RGB
      3: D := BitDepth;     // Indexed color
      4: D := BitDepth * 2; // Grayscale + Alpha
      6: D := BitDepth * 4; // RGBA
    else
      Exit;
    end;
    Result := (W > 0) and (H > 0) and (D > 0);
  end;


  // ----------------------------------------------------------
  // JPEG
  // ----------------------------------------------------------

  function ReadJPEG: Boolean;
  var
    Marker: Byte;
    SegmentLength: Word;
    Precision, Components: Byte;
  begin
    Result := False;

    // Skip SOI marker ($FFD8)
    Source.Position := OldPosition + 2;

    while Source.Position < Source.Size do begin

      // Each marker starts with $FF
      if ReadByte <> $FF then Exit;

      // Skip additional $FF fill bytes
      repeat
        Marker := ReadByte;
      until Marker <> $FF;

      case Marker of
        // EOI, SOS or invalid marker:
        // No SOF found before image data.
        $D9, $DA, $00: Exit;

        // Standalone markers without segment length
        $01, $D0..$D7: Continue;
      end;

      SegmentLength := ReadUInt16BE;
      if SegmentLength < 2 then Exit;
      if SegmentLength - 2 >
         Source.Size - Source.Position then Exit;

      case Marker of
        // Start Of Frame markers
        $C0, $C1, $C2, $C3,
        $C5, $C6, $C7,
        $C9, $CA, $CB,
        $CD, $CE, $CF:
        begin
          if SegmentLength < 8 then Exit;

          Precision  := ReadByte;
          H          := ReadUInt16BE;
          W          := ReadUInt16BE;
          Components := ReadByte;

          if SegmentLength <> 8 + 3 * Components then
            Exit;

          D := Cardinal(Precision) * Components;

          Result := (W > 0) and (H > 0) and (D > 0);
          Exit;
        end;

      else
        // Skip APPn, COM, DQT, DHT, etc.
        if not SkipBytes(SegmentLength - 2) then Exit;
      end;
    end;
  end;


  // ----------------------------------------------------------
  // BMP
  // ----------------------------------------------------------

  function ReadBMP: Boolean;
  var
    HeaderSize: Cardinal;
    SignedWidth, SignedHeight: Integer;
    Planes: Word;
  begin
    Result := False;

    // Skip BITMAPFILEHEADER (14 bytes)
    Source.Position := OldPosition + 14;

    HeaderSize := ReadUInt32LE;

    if HeaderSize = 12 then begin
      // BITMAPCOREHEADER (old OS/2 and Windows format)
      W := ReadUInt16LE;
      H := ReadUInt16LE;
      Planes := ReadUInt16LE;
      D      := ReadUInt16LE;
    end
    else if HeaderSize >= 40 then begin
      // BITMAPINFOHEADER and newer variants
      SignedWidth  := ReadInt32LE;
      SignedHeight := ReadInt32LE;
      if SignedWidth <= 0 then Exit;
      if SignedHeight = 0 then Exit;
      W := Cardinal(SignedWidth);
      // Negative height indicates a top-down bitmap.
      H := Cardinal(Abs(Int64(SignedHeight)));
      Planes := ReadUInt16LE;
      D      := ReadUInt16LE;
    end
    else
      Exit;
    Result := (Planes = 1)
          and (W > 0) and (H > 0) and (D > 0);
  end;


begin
  Result := False;

  Width          := 0;
  Height         := 0;
  ColorDepth     := 0;
  NumberOfColors := 0;
  W := 0;
  H := 0;
  D := 0;

  if not Assigned(Source) then Exit;

  OldPosition := Source.Position;
  try
    try
      Source.ReadBuffer(Signature, SizeOf(Signature));

      if (Signature[0] = $FF) and (Signature[1] = $D8) then
        Result := ReadJPEG

      else if (Signature[0] = $89)
          and (Signature[1] = $50)
          and (Signature[2] = $4E)
          and (Signature[3] = $47)
          and (Signature[4] = $0D)
          and (Signature[5] = $0A)
          and (Signature[6] = $1A)
          and (Signature[7] = $0A) then
        Result := ReadPNG

      else if (Signature[0] = $42)
          and (Signature[1] = $4D) then
        Result := ReadBMP;

      if Result then begin
        Width      := W;
        Height     := H;
        ColorDepth := D;
      end;

    except
      on E: EStreamError do
        Result := False;
    end;
  finally
    Source.Position := OldPosition;
  end;
end;




{ EAWBException }

constructor EAWBException.Create(const aType: teAWBExceptions);
begin
  inherited Create(TAWBExceptionMessages[aType]);
end;




end.
