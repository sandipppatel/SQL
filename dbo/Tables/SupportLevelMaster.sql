CREATE TABLE [dbo].[SupportLevelMaster] (
    [SupportLevelID]   INT              IDENTITY (1, 1) NOT NULL,
    [SupportLevelText] VARCHAR (100)    NOT NULL,
    [CompanyID]        INT              NULL,
    [IsActive]         BIT              CONSTRAINT [DF_SupportLevelMaster_IsActive] DEFAULT ((1)) NULL,
    [CreatedDate]      DATETIME         NULL,
    [CreatedBy]        INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [ModifiedBy]       INT              NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportLevelMaster] PRIMARY KEY CLUSTERED ([SupportLevelID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

