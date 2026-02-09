CREATE FUNCTION [dbo].[UDF_GetCandidateOA_Drug_BC_EndDates](

-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	21 Oct 2020
-- Description:	To get whether candidate's onboarding check list end date, background and drug test end dates are filled or not
-- Prameter :  SELECT dbo.UDF_GetCandidateOA_Drug_BC_EndDates(54)
-- =============================================
-- Add the parameters for the function here
@OfferAcceptedID INT = 0)
RETURNS INT
AS
     BEGIN
         -- Declare the return variable here
         DECLARE @RES INT= 1, @EndDateOAD DATETIME= NULL, @BGDCID INT= 0, @TempDrugID INT= 0, @C INT= 0, @Cnt INT= 1;
         DECLARE @EndDates ONBOARDINGCHECKLISTENDDATES;
         -- Add the T-SQL statements to compute the return value here
         -- Background id
         SELECT @BGDCID = BackgroundAndDrugCheckID
         FROM HiringBackgroundAndDrugCheck WITH (NOLOCK)
         WHERE OfferAcceptedID = @OfferAcceptedID;
         -- Drug id
         SELECT @TempDrugID = DrugTestID
         FROM DrugTest WITH (NOLOCK)
         WHERE BackgroundAndDrugCheckID = @BGDCID;
         -- Onboarding checklist date
    BEGIN
        INSERT INTO @EndDates
               SELECT EndDate,
                      ROW_NUMBER() OVER(ORDER BY EndDate) AS RN
               FROM OfferAcceptedChecklistDateTxn WITH (NOLOCK)
               WHERE OfferAcceptedID = @OfferAcceptedID;

        SELECT @C = COUNT(0) FROM @EndDates;

        WHILE @C > 0
            BEGIN
                DECLARE @Date DATETIME=
                (
                    SELECT TOP 1 EndDate
                    FROM @EndDates
                    WHERE RN = @Cnt
                );
                IF @Date IS NULL
                   OR @Date = ''
                    BEGIN
                        SET @RES = 0;
                    END;
                SET @C = @C - 1;
                SET @Cnt = @Cnt + 1;
            END;
    END;
         IF NOT EXISTS
         (
             SELECT 1
             FROM HiringBackgroundAndDrugCheckStartTxn WITH (NOLOCK)
             WHERE BackgroundAndDrugCheckID = @BGDCID
         )
             BEGIN
                 SET @RES = 0;
             END;
         ELSE
         IF NOT EXISTS
         (
             SELECT 1
             FROM DrugTestEndTxn WITH (NOLOCK)
             WHERE DrugTestID = @TempDrugID
         )
             BEGIN
                 SET @RES = 0;
             END;

         -- Return the result of the function
         RETURN @RES;
     END;

GO

