CREATE TABLE [dbo].[EngagementWorkProgressTypeMaster] (
    [EngagementWorkProgressTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [WorkProgressTypeName]         VARCHAR (50)     NOT NULL,
    [IsActive]                     BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                    INT              NOT NULL,
    [CreatedDate]                  DATETIME         NOT NULL,
    [ModifiedBy]                   INT              NULL,
    [ModifiedDate]                 DATETIME         NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementWorkProgressTypeMaster] PRIMARY KEY CLUSTERED ([EngagementWorkProgressTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

