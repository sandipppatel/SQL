CREATE TABLE [dbo].[PinCodeLatitudeLongitude] (
    [Unnamed: 0]    BIGINT           NULL,
    [country code]  VARCHAR (MAX)    NULL,
    [postal code]   FLOAT (53)       NULL,
    [place name]    VARCHAR (MAX)    NULL,
    [admin name1]   VARCHAR (MAX)    NULL,
    [admin code1]   FLOAT (53)       NULL,
    [admin name2]   VARCHAR (MAX)    NULL,
    [admin name2.1] FLOAT (53)       NULL,
    [admin code2]   VARCHAR (MAX)    NULL,
    [admin name2.2] FLOAT (53)       NULL,
    [latitude]      FLOAT (53)       NULL,
    [longitude]     FLOAT (53)       NULL,
    [accuracy]      FLOAT (53)       NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

