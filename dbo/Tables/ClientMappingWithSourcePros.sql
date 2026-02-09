CREATE TABLE [dbo].[ClientMappingWithSourcePros] (
    [ClientMappingWithSourceProsID] INT              IDENTITY (1, 1) NOT NULL,
    [SourceAbledClientID]           INT              NOT NULL,
    [SourceProsClientID]            INT              NOT NULL,
    [FinanceSourceAbledClientID]    INT              NULL,
    [FinanceSourceProsClientID]     INT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientMappingWithSourcePros] PRIMARY KEY CLUSTERED ([ClientMappingWithSourceProsID] ASC) WITH (FILLFACTOR = 90)
);


GO

