CREATE TABLE [dbo].[Meeting] (
    [MeetingId]                UNIQUEIDENTIFIER NOT NULL,
    [PortalId]                 INT              NOT NULL,
    [RoomId]                   NVARCHAR (100)   NOT NULL,
    [HostKey]                  NVARCHAR (50)    NOT NULL,
    [HmEncryptedLink]          NVARCHAR (MAX)   NOT NULL,
    [CandidateHmEncryptedLink] NVARCHAR (MAX)   NOT NULL,
    [MeetingFlag]              INT              CONSTRAINT [DF_Meeting_IsVideoMeeting] DEFAULT ((0)) NOT NULL,
    [StartTime]                DATETIME         NULL,
    [EndTime]                  DATETIME         NULL,
    [PrimaryKey]               NVARCHAR (512)   NULL,
    [CustomKey1]               NVARCHAR (512)   NULL,
    [CustomKeyDescription1]    NVARCHAR (512)   NULL,
    [CustomKey2]               NVARCHAR (512)   NULL,
    [CustomKeyDescription2]    NVARCHAR (512)   NULL,
    [CustomKey3]               NVARCHAR (512)   NULL,
    [CustomKeyDescription3]    NVARCHAR (512)   NULL,
    [CustomKey4]               NVARCHAR (512)   NULL,
    [CustomKeyDescription4]    NVARCHAR (512)   NULL,
    [CustomKey5]               NVARCHAR (512)   NULL,
    [CustomKeyDescription5]    NVARCHAR (512)   NULL,
    [CustomKey6]               NVARCHAR (512)   NULL,
    [CustomKeyDescription6]    NVARCHAR (512)   NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Meeting] PRIMARY KEY CLUSTERED ([MeetingId] ASC) WITH (FILLFACTOR = 90)
);


GO

