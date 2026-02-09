CREATE TABLE [dbo].[VeteranUserMilitaryServiceTypeMaster] (
    [VeteranUserMilitaryServiceTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserMilitaryServiceTypeText] VARCHAR (150)    NOT NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserMilitaryServiceTypeMaster] PRIMARY KEY CLUSTERED ([VeteranUserMilitaryServiceTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

