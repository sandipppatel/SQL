CREATE TABLE [dbo].[WorkplaceReadinessMaster] (
    [WorkplaceReadinessMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [Title]                      VARCHAR (500)    NULL,
    [Description]                VARCHAR (1000)   NOT NULL,
    [IsActive]                   BIT              CONSTRAINT [DF_WorkplaceReadinessMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_WorkplaceReadinessMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                  INT              NOT NULL,
    [ModifiedDate]               DATETIME         NULL,
    [ModifiedBy]                 INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_WorkplaceReadinessMaster] PRIMARY KEY CLUSTERED ([WorkplaceReadinessMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

