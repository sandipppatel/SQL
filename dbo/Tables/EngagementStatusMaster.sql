CREATE TABLE [dbo].[EngagementStatusMaster] (
    [EngagementStatusID] INT              IDENTITY (1, 1) NOT NULL,
    [StatusName]         VARCHAR (50)     NOT NULL,
    [EngagementTypeID]   INT              NOT NULL,
    [IsActive]           BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [CreatedDate]        DATETIME         NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementStatusMaster] PRIMARY KEY CLUSTERED ([EngagementStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

