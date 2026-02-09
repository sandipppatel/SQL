CREATE TABLE [dbo].[IntensityType] (
    [IntensityTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IntensityTypeText] VARCHAR (50)     NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_IntensityType_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IntensityType] PRIMARY KEY CLUSTERED ([IntensityTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

