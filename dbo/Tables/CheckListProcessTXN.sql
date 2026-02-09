CREATE TABLE [dbo].[CheckListProcessTXN] (
    [CheckListProcessTXNID] INT              IDENTITY (1, 1) NOT NULL,
    [CheckListSubProcessID] INT              NOT NULL,
    [UserID]                INT              NOT NULL,
    [ClientID]              INT              NOT NULL,
    [CreatedDate]           DATETIME         NULL,
    [CreatedBy]             INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [Answer]                BIT              NULL,
    [RepliedWithOtherText]  VARCHAR (MAX)    NULL,
    [EmailToCandidateID]    INT              NULL,
    [HeadSubProcessID]      INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckListProcessTXN] PRIMARY KEY CLUSTERED ([CheckListProcessTXNID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CheckListProcessTXN_CheckListSubProcessMaster] FOREIGN KEY ([CheckListSubProcessID], [CompanyID]) REFERENCES [dbo].[CheckListSubProcessMaster] ([SubProcessID], [CompanyID])
);


GO

