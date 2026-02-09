CREATE TABLE [dbo].[CreatedProfilesTxn] (
    [CreateProfilesTxnID]             INT              IDENTITY (1, 1) NOT NULL,
    [EmailReceiveFromSVCAttachmentID] INT              NOT NULL,
    [CandidateID]                     INT              NULL,
    [CreatedStatus]                   INT              NOT NULL,
    [CreatedDate]                     DATETIME         NOT NULL,
    [ModifiedDate]                    DATETIME         NULL,
    [BucketFileID]                    VARCHAR (250)    NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    [PortalNameID]                    INT              CONSTRAINT [DF__CreatedPr__Porta__006F2529] DEFAULT ((10)) NOT NULL,
    CONSTRAINT [PK_CreatedProfilesTxn] PRIMARY KEY CLUSTERED ([CreateProfilesTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailReceiveFromSVCAttachmentID]
    ON [dbo].[CreatedProfilesTxn]([EmailReceiveFromSVCAttachmentID] ASC) WITH (FILLFACTOR = 85);


GO

