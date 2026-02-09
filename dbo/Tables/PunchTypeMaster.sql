CREATE TABLE [dbo].[PunchTypeMaster] (
    [PunchTypeID]   INT            IDENTITY (1, 1) NOT NULL,
    [PunchTypeText] NVARCHAR (255) NULL,
    [IsActive]      BIT            DEFAULT ((1)) NULL,
    PRIMARY KEY CLUSTERED ([PunchTypeID] ASC) WITH (FILLFACTOR = 85)
);


GO

