CREATE TABLE [dbo].[InterviewLocation] (
    [InterviewLocationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [AddressID]           INT              NOT NULL,
    [InterviewID]         INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_InterviewLocation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewLocation] PRIMARY KEY CLUSTERED ([InterviewLocationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewLocation_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_InterviewLocation_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

