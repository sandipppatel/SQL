CREATE TYPE [dbo].[TT_SC_CandidateReferenceType] AS TABLE (
    [ID]             INT           NULL,
    [CandidateRefID] INT           NOT NULL,
    [ContactPerson]  VARCHAR (100) NULL,
    [ContactNumber]  VARCHAR (100) NULL,
    [RefFromCompany] VARCHAR (400) NULL,
    [Designation]    VARCHAR (100) NULL,
    [RefEmail]       VARCHAR (255) NULL,
    [IsRefChecked]   BIT           NULL,
    [RefTypeID]      INT           NOT NULL);


GO

