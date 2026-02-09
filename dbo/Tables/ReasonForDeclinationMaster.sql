CREATE TABLE [dbo].[ReasonForDeclinationMaster] (
    [ReasonForDeclinationID]   INT              IDENTITY (1, 1) NOT NULL,
    [ReasonForDeclinationText] VARCHAR (200)    NULL,
    [CompanyID]                TINYINT          NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReasonForDeclination] PRIMARY KEY CLUSTERED ([ReasonForDeclinationID] ASC) WITH (FILLFACTOR = 90)
);


GO

