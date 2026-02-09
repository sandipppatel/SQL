CREATE TABLE [dbo].[Erm_MedicaidActivityComplianceStatus] (
    [ActivityComplianceStatusId] INT            IDENTITY (1, 1) NOT NULL,
    [ComplianceStatus]           NVARCHAR (100) NULL,
    [Description]                NVARCHAR (255) NULL,
    [CreatedBy]                  INT            NOT NULL,
    [CreatedDate]                DATETIME       NOT NULL,
    [ModifiedBy]                 INT            NOT NULL,
    [ModifiedDate]               DATETIME       NULL,
    PRIMARY KEY CLUSTERED ([ActivityComplianceStatusId] ASC)
);


GO

