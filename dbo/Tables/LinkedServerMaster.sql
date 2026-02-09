CREATE TABLE [dbo].[LinkedServerMaster] (
    [LinkedServerID]   INT              IDENTITY (1, 1) NOT NULL,
    [LinkedServerName] VARCHAR (100)    NULL,
    [DatabaseName]     VARCHAR (100)    NOT NULL,
    [IsLinkedServer]   BIT              NOT NULL,
    [IsActive]         BIT              NOT NULL,
    [CreatedDate]      DATETIME         NOT NULL,
    [TalentChannelID]  INT              NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    [CompanyID]        INT              NULL,
    CONSTRAINT [PK_LinkedServerMaster] PRIMARY KEY CLUSTERED ([LinkedServerID] ASC) WITH (FILLFACTOR = 85)
);


GO

