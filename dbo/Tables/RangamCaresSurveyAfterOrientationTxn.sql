CREATE TABLE [dbo].[RangamCaresSurveyAfterOrientationTxn] (
    [RangamCaresSurveyEmailAfterOrentiationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]                             INT              NOT NULL,
    [EmailToCandidateID]                          INT              NOT NULL,
    [MailAttempt]                                 INT              NOT NULL,
    [CompanyID]                                   TINYINT          NULL,
    [LinkID]                                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RangamCaresSurveyAfterOrientationTxn] PRIMARY KEY CLUSTERED ([RangamCaresSurveyEmailAfterOrentiationTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

