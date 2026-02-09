CREATE TABLE [dbo].[EngagementEntryEntity] (
    [EngagementEntryEntityID] INT              IDENTITY (1, 1) NOT NULL,
    [EntryName]               VARCHAR (50)     NULL,
    [RefMasterTableName]      VARCHAR (100)    NULL,
    [RefObjPropType]          VARCHAR (100)    NULL,
    [RefObjPropName]          VARCHAR (100)    NULL,
    [ViewControlTypeID]       INT              NOT NULL,
    [IsActive]                BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementEntryEntity] PRIMARY KEY CLUSTERED ([EngagementEntryEntityID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EngagementEntryEntity_ViewControlTypeMaster] FOREIGN KEY ([ViewControlTypeID]) REFERENCES [dbo].[ViewControlTypeMaster] ([ViewControlTypeID])
);


GO

