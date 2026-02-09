CREATE TABLE [dbo].[EngagementWorkStructureTypeMaster] (
    [EngagementWorkStructureTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [WorkStructureTypeName]         VARCHAR (50)     NOT NULL,
    [IsActive]                      BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                     INT              NOT NULL,
    [CreatedDate]                   DATETIME         NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementWorkStructureTypeMaster] PRIMARY KEY CLUSTERED ([EngagementWorkStructureTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

