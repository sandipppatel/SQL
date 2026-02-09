CREATE TABLE [dbo].[PositionGroupMaster] (
    [PositionGroupMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [PositionGroupName]     VARCHAR (100)    NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_PositionGroupMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF_PositionGroupMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]             INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PositionGroupMaster] PRIMARY KEY CLUSTERED ([PositionGroupMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

