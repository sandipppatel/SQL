CREATE TABLE [dbo].[EngagementTypeMaster] (
    [EngagementTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [TypeName]         VARCHAR (100)    NOT NULL,
    [IsActive]         BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]        INT              NOT NULL,
    [CreatedDate]      DATETIME         NOT NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementTypeMaster] PRIMARY KEY CLUSTERED ([EngagementTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

