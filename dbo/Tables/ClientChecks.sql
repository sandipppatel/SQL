CREATE TABLE [dbo].[ClientChecks] (
    [ClientCheckID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]           INT              NOT NULL,
    [CheckID]            INT              NOT NULL,
    [Summary]            VARCHAR (2000)   NULL,
    [BackgroundAgency]   VARCHAR (1000)   NULL,
    [IsESignAcceptable]  BIT              CONSTRAINT [DF_ClientChecks_IsESignAcceptable] DEFAULT ((0)) NOT NULL,
    [IMPComplianceNotes] VARCHAR (MAX)    NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [ClientDivisionID]   INT              NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_ClientChecks_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientChecks] PRIMARY KEY CLUSTERED ([ClientCheckID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientChecks_CheckMaster] FOREIGN KEY ([CheckID]) REFERENCES [dbo].[CheckMaster] ([CheckID]),
    CONSTRAINT [FK_ClientChecks_ClientDivision] FOREIGN KEY ([ClientDivisionID]) REFERENCES [dbo].[ClientDivision] ([ClientDivisionID]),
    CONSTRAINT [FK_ClientChecks_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

