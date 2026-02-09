CREATE TABLE [dbo].[ProgramMaster] (
    [ProgramID]    INT          IDENTITY (1, 1) NOT NULL,
    [ProgramName]  VARCHAR (50) NOT NULL,
    [CreatedBy]    INT          DEFAULT ((1)) NOT NULL,
    [CreatedDate]  DATETIME     DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]   INT          DEFAULT ((1)) NOT NULL,
    [ModifiedDate] DATETIME     DEFAULT (getdate()) NOT NULL,
    [IsActive]     BIT          DEFAULT ((1)) NOT NULL,
    CONSTRAINT [PK_ProgramMaster] PRIMARY KEY CLUSTERED ([ProgramID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

