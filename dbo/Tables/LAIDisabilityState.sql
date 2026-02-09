CREATE TABLE [dbo].[LAIDisabilityState] (
    [StateID]      INT              NOT NULL,
    [APSE]         VARCHAR (5)      NULL,
    [DisabilityIn] VARCHAR (5)      NULL,
    [CESP]         INT              NULL,
    [AutismPrev]   DECIMAL (5, 2)   NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL
);


GO

