CREATE TABLE [dbo].[IntensityMaster] (
    [IntensityMasterID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IntensityLevel]       VARCHAR (50)     NULL,
    [IntensityDescription] VARCHAR (500)    NULL,
    [IntensityColor]       VARCHAR (50)     NULL,
    [IntensityTypeID]      INT              NOT NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_IntensityMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IntensityMaster] PRIMARY KEY CLUSTERED ([IntensityMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_IntensityMaster_IntensityType] FOREIGN KEY ([IntensityTypeID]) REFERENCES [dbo].[IntensityType] ([IntensityTypeID])
);


GO

