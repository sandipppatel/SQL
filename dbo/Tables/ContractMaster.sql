CREATE TABLE [dbo].[ContractMaster] (
    [ContractID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ContractName]   VARCHAR (100)    NOT NULL,
    [ContractNote]   VARCHAR (MAX)    NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_ContractMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsActive]       BIT              NOT NULL,
    [ContractTypeID] INT              NOT NULL,
    [CountryID]      INT              DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContractMaster] PRIMARY KEY CLUSTERED ([ContractID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ContractMaster_ContractTypeMaster] FOREIGN KEY ([ContractTypeID]) REFERENCES [dbo].[ContractTypeMaster] ([ContractTypeID])
);


GO

