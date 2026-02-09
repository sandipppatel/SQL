CREATE TYPE [dbo].[TT_SC_SupportProviderMembers] AS TABLE (
    [SrNo]             INT           NULL,
    [FirstName]        VARCHAR (100) NULL,
    [LastName]         VARCHAR (100) NULL,
    [Email]            VARCHAR (255) NULL,
    [RoleID]           INT           NULL,
    [JobTitle]         VARCHAR (100) NULL,
    [PhoneNumber]      VARCHAR (14)  NULL,
    [IsPrimaryContact] BIT           NULL);


GO

