CREATE TABLE [dbo].[ClientMenuConfig] (
    [ClientMenuConfigID] INT              IDENTITY (1, 1) NOT NULL,
    [MenuMasterID]       INT              NOT NULL,
    [ClientID]           INT              NOT NULL,
    [HasAccess]          BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [CreatedDate]        DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ClientMenuConfigID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

