CREATE TABLE [dbo].[CheckListSubProcessMaster] (
    [SubProcessID]       INT              IDENTITY (1, 1) NOT NULL,
    [SubProcessName]     VARCHAR (500)    NOT NULL,
    [ProcessID]          INT              NOT NULL,
    [IsNotes]            BIT              NOT NULL,
    [IsAttachment]       BIT              NOT NULL,
    [IsEmail]            BIT              NOT NULL,
    [IsReceivedYN]       BIT              NOT NULL,
    [CompanyID]          TINYINT          NOT NULL,
    [HeadSubProcessID]   INT              NULL,
    [SubProcessViewFile] VARCHAR (MAX)    NULL,
    [SubProcessViewName] VARCHAR (100)    NULL,
    [InputTypeID]        INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckListSubProcessMaster] PRIMARY KEY CLUSTERED ([SubProcessID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CheckListSubProcessMaster_CheckListSubProcessMaster] FOREIGN KEY ([SubProcessID], [CompanyID]) REFERENCES [dbo].[CheckListSubProcessMaster] ([SubProcessID], [CompanyID]),
    CONSTRAINT [FK_ProccessID_MgrID] FOREIGN KEY ([ProcessID], [CompanyID]) REFERENCES [dbo].[CheckListProcessMaster] ([ProcessID], [CompanyID])
);


GO

