CREATE TABLE [dbo].[EngagementConnectionToEmployerMaster] (
    [EngagementConnectionToEmployerID] INT              IDENTITY (1, 1) NOT NULL,
    [ConnectionName]                   VARCHAR (100)    NOT NULL,
    [IsActive]                         BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                        INT              NOT NULL,
    [CreatedDate]                      DATETIME         NOT NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementConnectionToEmployerMaster] PRIMARY KEY CLUSTERED ([EngagementConnectionToEmployerID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

