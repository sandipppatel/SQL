CREATE TABLE [dbo].[EmploymentVerification] (
    [EmploymentVerificationID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID]        INT              NOT NULL,
    [StartDate]                DATETIME         NOT NULL,
    [EndDate]                  DATETIME         NULL,
    [EmploymentPurposeID]      INT              NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         CONSTRAINT [DF_EmploymentVerification_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_EmploymentVerification_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentVerification] PRIMARY KEY CLUSTERED ([EmploymentVerificationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentVerification_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [fk_EmploymentVerification_EmploymentPurposeMaster] FOREIGN KEY ([EmploymentPurposeID]) REFERENCES [dbo].[EmploymentVerificationPurposeMaster] ([EmploymentPurposeID])
);


GO

