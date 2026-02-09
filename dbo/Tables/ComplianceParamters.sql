CREATE TABLE [dbo].[ComplianceParamters] (
    [ComplianceParmatersID]               INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]                     INT              NULL,
    [UpdatedI9Folder]                     INT              NULL,
    [UpdatedFolderWithHealthBenefitsForm] INT              NULL,
    [HeathInsuranceWaivers]               INT              NULL,
    [EEOCFiling]                          INT              NULL,
    [ErisaCompliance]                     INT              NULL,
    [Wotc]                                INT              NULL,
    [ClientDocumentsSignedUploaded]       INT              NULL,
    [ClientDocumentsExpirationManagment]  INT              NULL,
    [CreatedBy]                           INT              NULL,
    [CreatedDate]                         DATETIME         NULL,
    [ModifiedDate]                        DATETIME         NULL,
    [ModifiedBy]                          INT              NULL,
    [CompanyID]                           TINYINT          NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ComplianceParamters] PRIMARY KEY CLUSTERED ([ComplianceParmatersID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ComplianceParamters_OfferAccepted] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

