CREATE TABLE [dbo].[PreferredCommunicationMaster] (
    [PreferredCommunicationID]   INT              IDENTITY (1, 1) NOT NULL,
    [PreferredCommunicationText] VARCHAR (50)     NOT NULL,
    [PreferredCommunicationDesc] VARCHAR (500)    NOT NULL,
    [CreatedDate]                DATETIME         NOT NULL,
    [CompanyID]                  INT              NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PreferredCommunicationMaster] PRIMARY KEY CLUSTERED ([PreferredCommunicationID] ASC) WITH (FILLFACTOR = 90)
);


GO

