CREATE TABLE [dbo].[AMSubmissionLevelChecklist] (
    [AMSubmissionLevelChecklistID]              INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]                               INT              NULL,
    [CommunicationwithCandidateaftersubmission] BIT              NULL,
    [DiscussedClient]                           BIT              NULL,
    [DiscussedJobDetail]                        BIT              NULL,
    [VerifiedSkills]                            BIT              NULL,
    [VerifiedEducation]                         BIT              NULL,
    [VerifiedRate]                              BIT              NULL,
    [Verifiedpositionstype]                     BIT              NULL,
    [Availabilityforinterview]                  BIT              NULL,
    [Availabilitytostart]                       BIT              NULL,
    [AvailabilityforinterviewNotes]             VARCHAR (500)    NULL,
    [AvailabilitytostartNotes]                  VARCHAR (500)    NULL,
    [CreatedBy]                                 INT              NULL,
    [CreateDate]                                DATETIME         NULL,
    [ModifiedBy]                                INT              NULL,
    [ModifiedDate]                              DATETIME         NULL,
    [CompanyID]                                 TINYINT          NULL,
    [LinkID]                                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AMSubmissionLevelChecklist] PRIMARY KEY CLUSTERED ([AMSubmissionLevelChecklistID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

