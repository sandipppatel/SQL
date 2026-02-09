CREATE TYPE [dbo].[TT_SC_TenantThemeDataTxnType] AS TABLE (
    [TenantMasterId] INT             NOT NULL,
    [KeyName]        NVARCHAR (128)  NOT NULL,
    [Value]          NVARCHAR (1024) NOT NULL,
    [IsCustom]       BIT             NOT NULL);


GO

