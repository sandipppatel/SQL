CREATE TABLE [dbo].[InterviewMeetingPurposeMaster] (
    [InterviewMeetingPurposeID] INT              IDENTITY (1, 1) NOT NULL,
    [MeetingPurpose]            VARCHAR (100)    NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([InterviewMeetingPurposeID] ASC) WITH (FILLFACTOR = 90)
);


GO

