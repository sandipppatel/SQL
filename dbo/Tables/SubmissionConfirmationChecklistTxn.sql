CREATE TABLE [dbo].[SubmissionConfirmationChecklistTxn] (
    [SubmissionConfirmationChecklistTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]                          INT              NOT NULL,
    [IsEachPositionDiscussed]              BIT              NULL,
    [IsDateOfEmployementVerified]          BIT              NULL,
    [IsEmployersVerified]                  BIT              NULL,
    [Birthdate]                            VARCHAR (50)     NULL,
    [PartialSSN]                           VARCHAR (50)     NULL,
    [IsReadyToDriveDistance]               BIT              NULL,
    [PlanToCommute]                        INT              NULL,
    [UnderstandContractPostion]            BIT              NULL,
    [RateResponse]                         INT              NULL,
    [RateResponseText]                     VARCHAR (200)    NULL,
    [InterviewNotice]                      BIT              NULL,
    [InterviewNoticeText]                  VARCHAR (200)    NULL,
    [TimeToStartText]                      VARCHAR (200)    NULL,
    [IsRightToRepresentSent]               BIT              NULL,
    [IsRightToRepresentReceived]           BIT              NULL,
    [CreatedBy]                            INT              NULL,
    [CreateDate]                           DATETIME         NULL,
    [ModifiedBy]                           INT              NULL,
    [ModifiedDate]                         DATETIME         NULL,
    [CompanyID]                            TINYINT          NULL,
    [SummaryNotes]                         VARCHAR (500)    NULL,
    [IsBestNumberToReach]                  BIT              NULL,
    [BestTimeToReach]                      VARCHAR (200)    NULL,
    [IsEmailCorrect]                       BIT              NULL,
    [IsRequestForReference]                BIT              NULL,
    [RemotePosition]                       BIT              NULL,
    [RelocationPosition]                   BIT              NULL,
    [IsVerifiedGapInEmployment]            BIT              NULL,
    [IsCommunicationByEmail]               BIT              NULL,
    [IsCommunicationByPhone]               BIT              NULL,
    [IsCommunicationBySMS]                 BIT              NULL,
    [ThoughtsAboutRole]                    VARCHAR (500)    NULL,
    [AccomplishmentOfSkill]                VARCHAR (500)    NULL,
    [IntiativesInrole]                     VARCHAR (500)    NULL,
    [ReasonToWorkWithClient]               VARCHAR (500)    NULL,
    [CompanyMissionAppeal]                 VARCHAR (500)    NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionConfirmationChecklistTxn] PRIMARY KEY CLUSTERED ([SubmissionConfirmationChecklistTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionConfirmationChecklistTxn_SelectionID_CompanyID]
    ON [dbo].[SubmissionConfirmationChecklistTxn]([SelectionID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

