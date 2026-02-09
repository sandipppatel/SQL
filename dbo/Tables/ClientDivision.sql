CREATE TABLE [dbo].[ClientDivision] (
    [ClientDivisionID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DivisionTypeText] VARCHAR (250)    NULL,
    [ClientID]         INT              NULL,
    [CreatedBy]        INT              NULL,
    [CreatedDate]      DATETIME         CONSTRAINT [DF_ClientDivision_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_ClientDivision_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientDivision] PRIMARY KEY CLUSTERED ([ClientDivisionID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientDivision_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

