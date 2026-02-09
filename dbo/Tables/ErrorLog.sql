CREATE TABLE [dbo].[ErrorLog] (
    [ErrorLogID]   INT            IDENTITY (1, 1) NOT NULL,
    [FileName]     VARCHAR (50)   NULL,
    [DateTime]     DATETIME       CONSTRAINT [DF_ErrorLog_DateTime] DEFAULT (getdate()) NOT NULL,
    [ErrorMessage] NVARCHAR (MAX) NULL,
    [UserID]       INT            NULL,
    [ErrorType]    NVARCHAR (MAX) NULL,
    [TargetSite]   NVARCHAR (MAX) NULL,
    [LineNumber]   INT            NULL,
    [MethodName]   NVARCHAR (100) NULL,
    [ProjectType]  VARCHAR (50)   NULL
);


GO

