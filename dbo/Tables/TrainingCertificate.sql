CREATE TABLE [dbo].[TrainingCertificate] (
    [TrainingCertificateId]      INT              IDENTITY (1, 1) NOT NULL,
    [CertificateCode]            NVARCHAR (50)    NOT NULL,
    [HiringManagerTrainingTxnId] INT              NOT NULL,
    [CommunityMemberId]          INT              NOT NULL,
    [CommunityEventID]           INT              NOT NULL,
    [CommunityEventSlotID]       INT              NOT NULL,
    [HasIssued]                  BIT              CONSTRAINT [DF_TrainingCertificate_IsIssued] DEFAULT ((0)) NOT NULL,
    [IssuedOn]                   DATETIME         NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TrainingCertificate] PRIMARY KEY CLUSTERED ([TrainingCertificateId] ASC) WITH (FILLFACTOR = 90)
);


GO

