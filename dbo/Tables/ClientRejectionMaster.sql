CREATE TABLE [dbo].[ClientRejectionMaster] (
    [ClientRejectionID]    INT              IDENTITY (1, 1) NOT NULL,
    [RejectionText]        VARCHAR (100)    NOT NULL,
    [ClientStatusMasterId] INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientRejectionMaster] PRIMARY KEY CLUSTERED ([ClientRejectionID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientRejectionMaster_ClientStatusMaster] FOREIGN KEY ([ClientStatusMasterId]) REFERENCES [dbo].[ClientStatusMaster] ([ClientStatusMasterId])
);


GO

