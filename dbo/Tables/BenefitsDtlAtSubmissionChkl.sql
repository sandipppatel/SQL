CREATE TABLE [dbo].[BenefitsDtlAtSubmissionChkl] (
    [BenefitsDetailID]                     INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT              NOT NULL,
    [IntrestedInHealthBenefit]             BIT              NULL,
    [IntrestedDentalBenefit]               BIT              NULL,
    [Intrested401kBenefit]                 BIT              NULL,
    [VoluntraryBenefits]                   VARCHAR (50)     NULL,
    [CompanyID]                            TINYINT          NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_BenefitsDtlAtSubmissionChkL] PRIMARY KEY CLUSTERED ([BenefitsDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

