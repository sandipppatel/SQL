CREATE TABLE [dbo].[ClientMaturity] (
    [ClientMaturityID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MaturityText]        VARCHAR (25)     NOT NULL,
    [MaturityValue]       INT              NOT NULL,
    [MaturityDescription] VARCHAR (50)     NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ClientMaturity_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientMaturity] PRIMARY KEY CLUSTERED ([ClientMaturityID] ASC) WITH (FILLFACTOR = 90)
);


GO

