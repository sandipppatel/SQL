CREATE TYPE [dbo].[CaseDetailType] AS TABLE (
    [Key]         INT             NULL,
    [Value]       NVARCHAR (MAX)  NULL,
    [CreatedByID] INT             NULL,
    [File]        VARBINARY (MAX) NULL);


GO

