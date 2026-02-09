CREATE TABLE [dbo].[ReasonForTerminationMaster] (
    [ReasonForTerminationID]   INT              IDENTITY (1, 1) NOT NULL,
    [ReasonForTerminationText] VARCHAR (500)    NULL,
    [CompanyID]                TINYINT          NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReasonForTerminationMaster] PRIMARY KEY CLUSTERED ([ReasonForTerminationID] ASC) WITH (FILLFACTOR = 90)
);


GO

