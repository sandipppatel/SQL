CREATE TABLE [dbo].[TimeCardClient] (
    [TimeCardClientID]  INT IDENTITY (1, 1) NOT NULL,
    [ClientID]          INT NULL,
    [IsTimeCardEnabled] BIT DEFAULT ((1)) NOT NULL,
    PRIMARY KEY CLUSTERED ([TimeCardClientID] ASC) WITH (FILLFACTOR = 85),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

