CREATE TABLE [dbo].[ClientInteraction] (
    [ClientInteractionID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FileDocument]        VARBINARY (MAX)  NOT NULL,
    [FileType]            VARCHAR (255)    NOT NULL,
    [FileExtension]       VARCHAR (10)     NOT NULL,
    [FileName]            VARCHAR (300)    NOT NULL,
    [Description]         VARCHAR (255)    NULL,
    [ClientID]            INT              NOT NULL,
    [CreatedBy]           INT              NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_ClientInteraction_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ClientInteraction_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientInteraction] PRIMARY KEY CLUSTERED ([ClientInteractionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientInteraction_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

