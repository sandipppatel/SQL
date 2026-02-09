CREATE TYPE [dbo].[Beta_UpdateCandidatePassword] AS TABLE (
    [CandidateID]         INT            NOT NULL,
    [Email]               VARCHAR (50)   NOT NULL,
    [PasswordHashEncoded] NVARCHAR (MAX) NOT NULL,
    [Salt]                VARBINARY (32) NOT NULL);


GO

