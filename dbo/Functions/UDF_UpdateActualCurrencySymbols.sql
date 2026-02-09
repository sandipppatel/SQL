

CREATE FUNCTION [dbo].[UDF_UpdateActualCurrencySymbols]
--Change History                         
--SR.No       Name			Date          Changes                                   
--1		  Srishti Gaur   31/03/2025  Coomented a condition
(
    @MarketingNote NVARCHAR(MAX), 
    @CountryID INT,
	@ShowRate BIT = 1
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    DECLARE @CurrencySymbol NVARCHAR(10);

    -- Fetch the currency symbol from the CurrencyMaster table
    SELECT @CurrencySymbol = CurrencySymbol 
    FROM CurrencyMaster WITH(NOLOCK)
    WHERE CountryID = @CountryID;

    -- Default currency symbol if not found or invalid
    IF (@CurrencySymbol IS NULL OR @CurrencySymbol = '?')
    BEGIN
        SET @CurrencySymbol = N'$'; -- Default currency symbol
    END

	-- Check if there's a number after the '?' and replace it with the currency symbol
    --IF PATINDEX('%?%', @MarketingNote) > 0
    --BEGIN
    --    IF PATINDEX('%?%', @MarketingNote) > 0 AND PATINDEX('%?%[0-9]%', @MarketingNote) > 0
    --    BEGIN
    --        -- Replace '?' with currency symbol if a number follows it
    --        SET @MarketingNote = REPLACE(@MarketingNote, '?', @CurrencySymbol);
    --    END
    --END

	IF(@ShowRate = 1)
	BEGIN
	-- Replace patterns in the MarketingNote
    SET @MarketingNote = REPLACE(@MarketingNote, 
        '$#MinPayRate# - $#MaxPayRate# (#PayRateType#)', 
        @CurrencySymbol + '#MinPayRate# - ' + @CurrencySymbol + '#MaxPayRate# (#PayRateType#) (compensation based on experience and qualifications)'
    );
	 SET @MarketingNote = REPLACE(@MarketingNote, 
        '$#MinPayRate# per #PayRateType#', 
        @CurrencySymbol + '#MinPayRate# per #PayRateType#'
    );

    SET @MarketingNote = REPLACE(@MarketingNote, 
        '$#MaxPayRate# per #PayRateType#', 
        @CurrencySymbol + '#MaxPayRate# per #PayRateType#'
    );

    SET @MarketingNote = REPLACE(@MarketingNote, 
        '$#MinPayRate#&nbsp;per #PayRateType#', 
        @CurrencySymbol + '#MinPayRate# per #PayRateType#'
    );

    SET @MarketingNote = REPLACE(@MarketingNote, 
        '$#MaxPayRate#&nbsp;per #PayRateType#', 
        @CurrencySymbol + '#MaxPayRate# per #PayRateType#'
    );
	END
	 ELSE 
	 BEGIN
	 SET @MarketingNote = REPLACE(@MarketingNote, '$#MinPayRate# - $#MaxPayRate# (#PayRateType#)', '-');
	 	 SET @MarketingNote = REPLACE(@MarketingNote, '$#MinPayRate# per #PayRateType#', '-'); 
	 SET @MarketingNote = REPLACE(@MarketingNote, '$#MaxPayRate# per #PayRateType#', '-'); 
	 	 SET @MarketingNote = REPLACE(@MarketingNote, '$#MinPayRate#&nbsp;per #PayRateType#', '-'); 
		 	 SET @MarketingNote = REPLACE(@MarketingNote, '$#MaxPayRate#&nbsp;per #PayRateType#', '-'); 

	 END

    RETURN @MarketingNote;
END;

GO

