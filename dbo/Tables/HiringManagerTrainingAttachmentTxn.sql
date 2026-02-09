CREATE TABLE [dbo].[HiringManagerTrainingAttachmentTxn] (
    [HiringManagerTrainingAttachmentTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [HiringManagerTrainingTxnID]           INT              NOT NULL,
    [FileName]                             VARCHAR (100)    NOT NULL,
    [FileContent]                          VARBINARY (MAX)  NOT NULL,
    [CreatedDate]                          DATETIME         CONSTRAINT [DF_HiringManagerTrainingAttachmentTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                         DATETIME         NULL,
    [CreatedBy]                            INT              NOT NULL,
    [ModifiedBy]                           INT              NULL,
    [IsActive]                             BIT              DEFAULT ((1)) NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HiringManagerTrainingAttachmentTxn] PRIMARY KEY CLUSTERED ([HiringManagerTrainingAttachmentTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_HiringManagerTrainingAttachmentTxn_HiringManagerTrainingTxn] FOREIGN KEY ([HiringManagerTrainingTxnID]) REFERENCES [dbo].[HiringManagerTrainingTxn] ([HiringManagerTrainingTxnID])
);


GO

