CREATE TABLE [dbo].[MeetingParticipant] (
    [MeetingParticipantId] INT              IDENTITY (1, 1) NOT NULL,
    [MeetingId]            UNIQUEIDENTIFIER NOT NULL,
    [IsHost]               BIT              CONSTRAINT [DF_MeetingParticipant_IsHost] DEFAULT ((0)) NOT NULL,
    [UserId]               NVARCHAR (100)   NOT NULL,
    [JoinedTime]           DATETIME         NOT NULL,
    [LeaveTime]            DATETIME         NULL,
    [RefreshTime]          DATETIME         NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MeetingParticipant] PRIMARY KEY CLUSTERED ([MeetingParticipantId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_MeetingParticipant_Meeting] FOREIGN KEY ([MeetingId]) REFERENCES [dbo].[Meeting] ([MeetingId])
);


GO

