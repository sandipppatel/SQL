CREATE TABLE [dbo].[EngagementModuleEntry] (
    [EngagementModuleEntryID] INT              IDENTITY (1, 1) NOT NULL,
    [EngagementEntryTypeID]   INT              NOT NULL,
    [EntityLabel]             VARCHAR (200)    NOT NULL,
    [ToolTipText]             VARCHAR (1000)   NULL,
    [PlaceholderText]         VARCHAR (100)    NULL,
    [MinValue]                INT              NULL,
    [MaxValue]                INT              NULL,
    [MinLength]               INT              NULL,
    [MaxLength]               INT              NULL,
    [IsActive]                BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementModuleEntry] PRIMARY KEY CLUSTERED ([EngagementModuleEntryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

