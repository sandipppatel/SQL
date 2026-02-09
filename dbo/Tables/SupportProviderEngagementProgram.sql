CREATE TABLE [dbo].[SupportProviderEngagementProgram] (
    [SupportProviderEngagementProgramID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderID]                  INT              NOT NULL,
    [ProgramName]                        VARCHAR (200)    NULL,
    [ProgramDescription]                 VARCHAR (1000)   NULL,
    [StartDate]                          DATE             NOT NULL,
    [EndDate]                            DATE             NOT NULL,
    [IsDefaultForCompany]                BIT              DEFAULT ((0)) NOT NULL,
    [IsActive]                           BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                          INT              NOT NULL,
    [CreatedDate]                        DATETIME         NOT NULL,
    [ModifiedBy]                         INT              NULL,
    [ModifiedDate]                       DATETIME         NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderEngagementProgramID] PRIMARY KEY CLUSTERED ([SupportProviderEngagementProgramID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderEngagementProgram_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

