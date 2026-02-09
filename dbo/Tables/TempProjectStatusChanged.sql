CREATE TABLE [dbo].[TempProjectStatusChanged] (
    [ID]               INT              IDENTITY (1, 1) NOT NULL,
    [UserId]           INT              NULL,
    [EmploymentOAXTID] INT              NULL,
    [ModifyDate]       DATETIME         NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_TempProjectStatusChanged_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL
);


GO

