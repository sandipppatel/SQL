CREATE TABLE [dbo].[EmploymentTrainingPurposeMaster] (
    [EmploymentTrainingPurposeID] INT              IDENTITY (1, 1) NOT NULL,
    [PurposeText]                 VARCHAR (50)     NOT NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_EmploymentTrainingPurposeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentTrainingPurposeMaster] PRIMARY KEY CLUSTERED ([EmploymentTrainingPurposeID] ASC) WITH (FILLFACTOR = 90)
);


GO

