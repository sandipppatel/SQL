CREATE TABLE [dbo].[JobAlertMaster] (
    [JobAlertMasterID]        INT              IDENTITY (1, 1) NOT NULL,
    [AlertName]               VARCHAR (1000)   NOT NULL,
    [Email]                   VARCHAR (255)    NOT NULL,
    [Keywords]                VARCHAR (1000)   NOT NULL,
    [Frequency]               VARCHAR (50)     NOT NULL,
    [IsAlertActive]           BIT              NOT NULL,
    [CreatedDate]             DATETIME         NOT NULL,
    [ModifiedDate]            DATETIME         NULL,
    [IsCandidateWithoutLogin] BIT              NULL,
    [SetAlternateDate]        DATETIME         NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobAlertMaster] PRIMARY KEY CLUSTERED ([JobAlertMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

