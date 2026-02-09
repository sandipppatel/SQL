CREATE TABLE [dbo].[ECampaing] (
    [ID]         BIGINT           NULL,
    [EmailValid] NVARCHAR (255)   NULL,
    [MayBeValid] NVARCHAR (255)   NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL
);


GO

CREATE NONCLUSTERED INDEX [IX_ECampaing]
    ON [dbo].[ECampaing]([ID] ASC) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_ECampaing_EmailValid]
    ON [dbo].[ECampaing]([EmailValid] ASC) WITH (FILLFACTOR = 90);


GO

