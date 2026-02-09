CREATE TABLE [dbo].[ClientAmendment] (
    [ClientAmendmentID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]             INT              NOT NULL,
    [AmendmentName]        VARCHAR (500)    NOT NULL,
    [Details]              VARCHAR (2000)   NULL,
    [EffectiveDate]        DATETIME         NULL,
    [RequestedBy]          VARCHAR (100)    NOT NULL,
    [RequestedReceiveDate] DATETIME         CONSTRAINT [DF_ClientAmendment_RequestedReceiveDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]            INT              NOT NULL,
    [CreatedDate]          DATETIME         CONSTRAINT [DF_ClientAmendment_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]           INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_ClientAmendment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientAmendment] PRIMARY KEY CLUSTERED ([ClientAmendmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientAmendment_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientAmendment_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'ClientAmendment', @level2type = N'COLUMN', @level2name = N'Details';


GO

EXECUTE sp_addextendedproperty @name = N'Owner', @value = N'Sandip Patel.  Requested by :Aashita Patel <aashita@rangam.com>', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'ClientAmendment';


GO

EXECUTE sp_addextendedproperty @name = N'Description', @value = N'capability to update all the new and existing client’s amendment’s in a system which is confidential and accessible to Management and HR / Compliance only. ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'ClientAmendment';


GO

