CREATE TABLE [dbo].[AuditLog] (
    [AuditLogID]           INT            IDENTITY (1, 1) NOT NULL,
    [MemberTypeTableName]  NVARCHAR (150) NOT NULL,
    [MemberTypePrimaryKey] INT            NOT NULL,
    [LogLabel]             NVARCHAR (500) NOT NULL,
    [LogDescription]       NVARCHAR (MAX) NULL,
    [LogTypeTableName]     NVARCHAR (150) NULL,
    [LogTypePrimaryKey]    INT            NULL,
    [IpAddress]            NVARCHAR (30)  NOT NULL,
    [BrowserInfo]          NVARCHAR (MAX) NOT NULL,
    [DeviceName]           NVARCHAR (100) NULL,
    [CreatedDate]          DATETIME       CONSTRAINT [DF_AuditLog_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]            INT            NOT NULL,
    [UpdatedDate]          DATETIME       NULL,
    [UpdatedBy]            INT            NULL,
    [AuditModuleMasterID]  INT            NULL
);


GO

