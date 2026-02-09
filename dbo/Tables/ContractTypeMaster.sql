CREATE TABLE [dbo].[ContractTypeMaster] (
    [ContractTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ContractTypeText] VARCHAR (50)     NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_ContractTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContractTypeMaster] PRIMARY KEY CLUSTERED ([ContractTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

