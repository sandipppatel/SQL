CREATE TABLE [dbo].[InterviewMaster] (
    [InterviewID]               INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientHiringManagerID]     INT              NULL,
    [InterviewAppeal]           INT              NOT NULL,
    [InterviewType]             INT              NOT NULL,
    [InterviewDateTime]         DATETIME         NOT NULL,
    [InterviewResultID]         INT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_InterviewMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [InterviewComment]          VARCHAR (8000)   NULL,
    [VideoLinks]                VARCHAR (500)    NULL,
    [IsCandidateCalling]        BIT              NULL,
    [ManagerPhone]              VARCHAR (100)    NULL,
    [Duration]                  VARCHAR (20)     NULL,
    [InterviewEndTime]          VARCHAR (8)      NULL,
    [InterviewStartTime]        VARCHAR (8)      NULL,
    [MeetingName]               VARCHAR (250)    NULL,
    [InterviewMeetingPurposeID] INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewMaster] PRIMARY KEY CLUSTERED ([InterviewID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewMaster_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    CONSTRAINT [FK_InterviewMaster_InterviewMeetingPurposeMaster] FOREIGN KEY ([InterviewMeetingPurposeID]) REFERENCES [dbo].[InterviewMeetingPurposeMaster] ([InterviewMeetingPurposeID]),
    CONSTRAINT [FK_InterviewMaster_InterviewResult] FOREIGN KEY ([InterviewResultID]) REFERENCES [dbo].[InterviewResultMaster] ([InterviewResultID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_InterviewMaster_InterviewDateTime]
    ON [dbo].[InterviewMaster]([InterviewDateTime] ASC)
    INCLUDE([InterviewID], [InterviewType], [InterviewResultID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

