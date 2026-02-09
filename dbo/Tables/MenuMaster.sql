CREATE TABLE [dbo].[MenuMaster] (
    [MenuID]       INT              IDENTITY (1, 1) NOT NULL,
    [ParentID]     INT              NULL,
    [MenuTitle]    VARCHAR (80)     NULL,
    [Description]  VARCHAR (250)    NULL,
    [ResourceKey]  VARCHAR (250)    NULL,
    [CompanyID]    TINYINT          NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    [ModifiedDate] DATETIME         NULL,
    [IsActive]     BIT              CONSTRAINT [DF__MenuMaste__IsAct__387C02F3] DEFAULT ((1)) NOT NULL,
    PRIMARY KEY CLUSTERED ([MenuID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([ParentID]) REFERENCES [dbo].[MenuMaster] ([MenuID])
);


GO

