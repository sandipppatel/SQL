CREATE TABLE [dbo].[CandidateAuthentication] (
    [CandidateAuthenticationID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]               INT              NULL,
    [AuthToken]                 VARCHAR (1024)   NOT NULL,
    [Email]                     VARCHAR (255)    NOT NULL,
    [FirstName]                 VARCHAR (255)    NULL,
    [LastName]                  VARCHAR (255)    NULL,
    [IsActive]                  BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]               DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]              DATETIME         NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL
);


GO

