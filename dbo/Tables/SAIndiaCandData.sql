CREATE TABLE [dbo].[SAIndiaCandData] (
    [CandidateID]     BIGINT           NULL,
    [CandidateName]   VARCHAR (MAX)    NULL,
    [FirstName]       VARCHAR (MAX)    NULL,
    [LastName]        VARCHAR (MAX)    NULL,
    [Email]           VARCHAR (MAX)    NULL,
    [Home]            FLOAT (53)       NULL,
    [Fax]             FLOAT (53)       NULL,
    [Mobile]          VARCHAR (MAX)    NULL,
    [Work]            FLOAT (53)       NULL,
    [WorkExt]         FLOAT (53)       NULL,
    [Relocation]      BIGINT           NULL,
    [Latitude]        FLOAT (53)       NULL,
    [Longitude]       FLOAT (53)       NULL,
    [VerifiedByEmail] BIGINT           NULL,
    [IsRAR]           BIGINT           NULL,
    [Address]         VARCHAR (MAX)    NULL,
    [Address2]        FLOAT (53)       NULL,
    [City]            VARCHAR (MAX)    NULL,
    [State]           VARCHAR (MAX)    NULL,
    [ZipCode]         FLOAT (53)       NULL,
    [Password]        VARCHAR (MAX)    NULL,
    [PortalName]      VARCHAR (MAX)    NULL,
    [JobInterests]    VARCHAR (MAX)    NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

