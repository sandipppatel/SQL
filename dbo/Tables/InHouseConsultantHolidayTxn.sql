CREATE TABLE [dbo].[InHouseConsultantHolidayTxn] (
    [InHouseconsultantHolidays]  INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedContractTxnID] INT              NULL,
    [PaidHolidays]               INT              NULL,
    [VacationHolidays]           INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InHouseConsultantHolidayTxn] PRIMARY KEY CLUSTERED ([InHouseconsultantHolidays] ASC) WITH (FILLFACTOR = 90)
);


GO

