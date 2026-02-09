CREATE TABLE [dbo].[PopulationSupportMaster] (
    [PopulationSupportID] TINYINT          IDENTITY (1, 1) NOT NULL,
    [Description]         VARCHAR (100)    NOT NULL,
    [IsActive]            BIT              NULL,
    [CreatedDate]         DATETIME         NULL,
    [CreatedBy]           INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [ModifiedBy]          INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PopulationSupportMaster] PRIMARY KEY CLUSTERED ([PopulationSupportID] ASC) WITH (FILLFACTOR = 90)
);


GO

