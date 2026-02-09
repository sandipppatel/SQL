CREATE TABLE [dbo].[InterviewDetail] (
    [InterviewDetailID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InterviewID]                  INT              NOT NULL,
    [ClientHiringManagerID]        INT              NULL,
    [InterviewAppeal]              INT              NOT NULL,
    [InterviewType]                INT              NOT NULL,
    [InterviewDateTime]            DATETIME         NOT NULL,
    [DressCode]                    VARCHAR (100)    NULL,
    [Notes]                        VARCHAR (MAX)    NULL,
    [ClientFeedbackDescription]    VARCHAR (MAX)    NULL,
    [CandidateFeedbackDescription] VARCHAR (MAX)    NULL,
    [InterviewResultID]            INT              NOT NULL,
    [RefDocumentFile]              VARBINARY (MAX)  NULL,
    [RefDocumentName]              VARCHAR (300)    NULL,
    [RefDocumentType]              VARCHAR (255)    NULL,
    [PhoneNumber]                  VARCHAR (15)     NULL,
    [PhoneTypeID]                  INT              NULL,
    [AddressID]                    INT              NULL,
    [UserID]                       INT              NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_InterviewDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [InterviewComment]             VARCHAR (8000)   NULL,
    [VideoLinks]                   VARCHAR (500)    NULL,
    [IsCandidateCalling]           BIT              NULL,
    [ManagerPhone]                 VARCHAR (100)    NULL,
    [GoogleMapsUrl]                VARCHAR (1000)   NULL,
    [EnteranceFile]                VARBINARY (MAX)  NULL,
    [EnteranceFileName]            VARCHAR (300)    NULL,
    [EnteranceFileType]            VARCHAR (255)    NULL,
    [PointOfContactUserID]         INT              NULL,
    [Duration]                     VARCHAR (20)     NULL,
    [VirtualJobFairEventId]        INT              NULL,
    [VirtualJobFairVideoTypeId]    INT              NULL,
    [InterviewEndTime]             VARCHAR (8)      NULL,
    [TimeZoneId]                   INT              NULL,
    [VideoUrl]                     VARCHAR (1000)   NULL,
    [InterviewStartTime]           VARCHAR (8)      NULL,
    [InterviewMeetingPurposeID]    INT              NULL,
    [MeetingName]                  VARCHAR (250)    NULL,
    [CandidateTimeZoneID]          INT              NULL,
    [ClientFollowup]               VARCHAR (8000)   NULL,
    [CandidateThankYouNote]        VARCHAR (MAX)    NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewDetail] PRIMARY KEY CLUSTERED ([InterviewDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewDetail_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_InterviewDetail_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    CONSTRAINT [FK_InterviewDetail_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID]),
    CONSTRAINT [FK_InterviewDetail_InterviewMeetingPurposeMaster] FOREIGN KEY ([InterviewMeetingPurposeID]) REFERENCES [dbo].[InterviewMeetingPurposeMaster] ([InterviewMeetingPurposeID]),
    CONSTRAINT [FK_InterviewDetail_InterviewResult] FOREIGN KEY ([InterviewResultID]) REFERENCES [dbo].[InterviewResultMaster] ([InterviewResultID]),
    CONSTRAINT [FK_InterviewDetail_PhoneTypeMaster] FOREIGN KEY ([PhoneTypeID]) REFERENCES [dbo].[PhoneTypeMaster] ([PhoneTypeID]),
    CONSTRAINT [FK_InterviewDetail_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_InterviewDetail_InterviewID]
    ON [dbo].[InterviewDetail]([InterviewID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_InterviewDetail_InterviewID_InterviewDetailID]
    ON [dbo].[InterviewDetail]([InterviewID] ASC, [InterviewDetailID] DESC)
    INCLUDE([InterviewDateTime]);


GO

