CREATE TABLE [dbo].[EmploymentVerificationPurposeMaster] (
    [EmploymentPurposeID]   INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentPurposeText] VARCHAR (50)     NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_EmploymentVerificationPurposeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [pk_EmploymentPurposeMaster] PRIMARY KEY CLUSTERED ([EmploymentPurposeID] ASC) WITH (FILLFACTOR = 90)
);


GO

