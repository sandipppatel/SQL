CREATE TABLE [dbo].[CaseManagementRequestNote] (
    [NoteID]      INT            IDENTITY (1, 1) NOT NULL,
    [RequestID]   INT            NOT NULL,
    [Note]        NVARCHAR (MAX) NOT NULL,
    [CreatedByID] INT            NOT NULL,
    [CreatedOn]   DATETIME       CONSTRAINT [DF_RequestNote_CreatedOn] DEFAULT (getdate()) NOT NULL,
    [NoteType]    INT            NULL,
    CONSTRAINT [PK_CaseManagementRequestNote] PRIMARY KEY CLUSTERED ([NoteID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_RequestNote_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID])
);


GO

