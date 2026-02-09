CREATE TABLE [dbo].[ContactPreferenceDtlAtSubmissionChkl] (
    [ContactPreferenceDtlID]               INT           IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT           NOT NULL,
    [IsMobile]                             BIT           NULL,
    [IsHome]                               BIT           NULL,
    [IsWork]                               BIT           NULL,
    [IsEmail]                              BIT           NULL,
    [AlternateNumber]                      VARCHAR (15)  NULL,
    [AlternativeEmail]                     VARCHAR (255) NULL,
    [CompanyID]                            TINYINT       NOT NULL,
    [SelectedAdditionalEmails]             VARCHAR (255) NULL,
    PRIMARY KEY CLUSTERED ([ContactPreferenceDtlID] ASC)
);


GO

