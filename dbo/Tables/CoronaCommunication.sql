CREATE TABLE [dbo].[CoronaCommunication] (
    [CoronaCommunicationID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]              VARCHAR (250)    NULL,
    [CommunicationSubject]  VARCHAR (500)    NULL,
    [CommunicationMessage]  NVARCHAR (MAX)   NULL,
    [IsClientRequest]       BIT              NULL,
    [EmailReceivedDate]     DATETIME         NULL,
    [EmailSentDate]         DATETIME         NULL,
    [IsActive]              BIT              NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CoronaCommunication] PRIMARY KEY CLUSTERED ([CoronaCommunicationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

