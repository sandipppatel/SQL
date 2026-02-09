CREATE TABLE [dbo].[CaseManagementErrorLog] (
    [ErrorLogID]   INT            IDENTITY (1, 1) NOT NULL,
    [FileName]     VARCHAR (50)   NULL,
    [DateTime]     DATETIME       NOT NULL,
    [ErrorMessage] NVARCHAR (MAX) NULL,
    [UserID]       INT            NULL,
    [ErrorType]    NVARCHAR (MAX) NULL,
    [TargetSite]   NVARCHAR (MAX) NULL,
    [LineNumber]   INT            NULL,
    [MethodName]   NVARCHAR (100) NULL,
    [ProjectType]  VARCHAR (50)   NULL,
    CONSTRAINT [PK_CaseManagementErrorLog] PRIMARY KEY CLUSTERED ([ErrorLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

