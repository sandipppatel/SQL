CREATE TABLE [dbo].[InterviewAttendeesTxn] (
    [InterviewAttendeesTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientHiringManagerID]   INT              NOT NULL,
    [InterviewID]             INT              NOT NULL,
    [IsConfirm]               INT              CONSTRAINT [DF_InterviewAttendeesTxn_IsConfirm] DEFAULT ((0)) NOT NULL,
    [InterviewDetailID]       INT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewAttendeesTxn] PRIMARY KEY CLUSTERED ([InterviewAttendeesTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([InterviewDetailID]) REFERENCES [dbo].[InterviewDetail] ([InterviewDetailID]),
    FOREIGN KEY ([InterviewDetailID]) REFERENCES [dbo].[InterviewDetail] ([InterviewDetailID]),
    CONSTRAINT [FK_InterviewAttendeesTxn_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    CONSTRAINT [FK_InterviewAttendeesTxn_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

