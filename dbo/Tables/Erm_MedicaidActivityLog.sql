CREATE TABLE [dbo].[Erm_MedicaidActivityLog] (
    [ActivityLogId]              INT             IDENTITY (1, 1) NOT NULL,
    [ActivityDate]               DATETIME        NOT NULL,
    [Duration]                   INT             NOT NULL,
    [ActivityTypeId]             INT             NOT NULL,
    [ActivityComplianceStatusId] INT             NOT NULL,
    [ActivityOrgName]            NVARCHAR (1000) NULL,
    [OrgContact]                 NVARCHAR (500)  NULL,
    [Notes]                      NVARCHAR (MAX)  NULL,
    [CreatedBy]                  INT             NOT NULL,
    [CreatedDate]                DATETIME        DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                 INT             NOT NULL,
    [ModifiedDate]               DATETIME        NULL,
    PRIMARY KEY CLUSTERED ([ActivityLogId] ASC),
    FOREIGN KEY ([ActivityComplianceStatusId]) REFERENCES [dbo].[Erm_MedicaidActivityComplianceStatus] ([ActivityComplianceStatusId]),
    FOREIGN KEY ([ActivityTypeId]) REFERENCES [dbo].[Erm_MedicaidActivityTypes] ([ActivityTypeId])
);


GO

