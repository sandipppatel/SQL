CREATE TABLE [dbo].[AMInterviewLevelChecklist] (
    [AMInterviewLevelChecklistID]     INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]                     INT              NULL,
    [Interviewconfirmed]              BIT              NULL,
    [InterviewAcceptedinclientPortal] BIT              NULL,
    [Interviewpreparations]           BIT              NULL,
    [Callpriortointerview]            BIT              NULL,
    [DiscussedClient]                 BIT              NULL,
    [InterviewDiscussedJobDetail]     BIT              NULL,
    [InterviewVerifiedSkills]         BIT              NULL,
    [InterviewVerifiedEducation]      BIT              NULL,
    [InterviewVerifiedRate]           BIT              NULL,
    [InterviewVerifiedpositionstype]  BIT              NULL,
    [Callafterinterview]              BIT              NULL,
    [CallafterinterviewNotes]         VARCHAR (500)    NULL,
    [ISWhatExpectNext]                INT              NULL,
    [ISConcierge]                     INT              NULL,
    [CreatedBy]                       INT              NULL,
    [CreateDate]                      DATETIME         NULL,
    [ModifiedBy]                      INT              NULL,
    [ModifiedDate]                    DATETIME         NULL,
    [CompanyID]                       TINYINT          NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AMInterviewLevelChecklist] PRIMARY KEY CLUSTERED ([AMInterviewLevelChecklistID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

