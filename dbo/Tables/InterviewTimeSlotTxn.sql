CREATE TABLE [dbo].[InterviewTimeSlotTxn] (
    [InterviewTimeSlotTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [InterviewID]               INT              NOT NULL,
    [InterviewStartTime]        VARCHAR (8)      NULL,
    [InterviewEndTime]          VARCHAR (8)      NULL,
    [InterviewDateTime]         DATETIME         NOT NULL,
    [IsActive]                  BIT              DEFAULT ((1)) NULL,
    [UserTypeID]                TINYINT          NULL,
    [InterviewMeetingPurposeID] INT              NULL,
    [InterviewDetailID]         INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([InterviewTimeSlotTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([InterviewDetailID]) REFERENCES [dbo].[InterviewDetail] ([InterviewDetailID]),
    CONSTRAINT [FK_InterviewMaster_InterviewTimeSlotTxn] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID]),
    CONSTRAINT [FK_InterviewTimeSlotTxn_InterviewMeetingPurposeMaster_InterviewMeetingPurposeID] FOREIGN KEY ([InterviewMeetingPurposeID]) REFERENCES [dbo].[InterviewMeetingPurposeMaster] ([InterviewMeetingPurposeID]),
    CONSTRAINT [FK_InterviewTimeSlotTxn_UserTypeMaster] FOREIGN KEY ([UserTypeID]) REFERENCES [dbo].[UserTypeMaster] ([UserTypeID])
);


GO

