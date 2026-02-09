CREATE TABLE [dbo].[TSCJobCollection] (
    [JobID]          INT              NOT NULL,
    [Client]         VARCHAR (250)    NOT NULL,
    [JobTitle]       VARCHAR (200)    NOT NULL,
    [Source]         VARCHAR (13)     NOT NULL,
    [Location]       VARCHAR (200)    NULL,
    [JobDescription] VARCHAR (MAX)    NULL,
    [AAIScore]       DECIMAL (5, 2)   NULL,
    [DAIScore]       DECIMAL (5, 2)   NULL,
    [NAIScore]       DECIMAL (5, 2)   NULL,
    [TAIScore]       DECIMAL (5, 2)   NULL,
    [RequirementID]  INT              NOT NULL,
    [AnnouncedOn]    DATETIME         NULL,
    [ClosedBy]       DATETIME         NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL
);


GO

