CREATE TABLE [dbo].[IndiaPinCodeInfo] (
    [PostOfficeName] VARCHAR (MAX)    NULL,
    [PinCode]        NVARCHAR (16)    NULL,
    [Taluka]         VARCHAR (MAX)    NULL,
    [DistrictName]   VARCHAR (MAX)    NULL,
    [StateName]      VARCHAR (MAX)    NULL,
    [Longitude]      FLOAT (53)       NULL,
    [Latitude]       FLOAT (53)       NULL,
    [ID]             INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__IndiaPin__3214EC2750F897A6] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90)
);


GO

