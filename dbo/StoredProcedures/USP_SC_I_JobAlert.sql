
CREATE PROCEDURE[USP_SC_I_JobAlert] 
-- =============================================
/*
Author		 :	Vishakha thorave
Created date :	27 oct 2022
Description  :	Get Job Alert List
Parameter	 :	EXEC [USP_SC_Get_JobAlertList] 12
*/
-- =============================================
@CandidateID INT = 0,
@AlertName Varchar(100) =null,
@Email Varchar(100) =null,
@Keyword Varchar(100) =null,
@RemoteOptionTypeID INT = 0,
@CategoryID INT = 0,
@ClientID INT = 0,
@ZIPCode Varchar(100) =null,
@CityID INT = 0,
@StateID INT = 0,
@CountryID INT = 0,
@Radius INT = 0,
@Frequency Varchar(100) =null,
@FrequencyDay Varchar(100) =null
AS
    BEGIN
        BEGIN TRY

		declare @Id INT = 0;
            SET NOCOUNT ON;
			 Insert into CandidateJobAlert
			 (
			     CandidateID,
                 AlertName,
                 Email,
                 Keyword,
                 RemoteOptionTypeID,
                 CategoryID,
                 ClientID)
			 values
			  (
			     @CandidateID,
                 @AlertName,
                 @Email,
                 @Keyword ,
                 @RemoteOptionTypeID,
                 @CategoryID,
                 @ClientID)

			SET @Id=(SELECT IDENT_CURRENT('CandidateJobAlert'))

			IF(@Id > 0)
			  BEGIN
			    Insert into CandidateJobAlertLocationTxn
			    (
			       CandidateJobAlertID,
                   ZIPCode,
                   CityID,
                   StateID,
                   CountryID,
                   Radius)
			    values
			    (
				   @Id,
			       @ZIPCode,
			       @CityID,
                   @StateID,
			       @CountryID,
			       @Radius)
              END
			IF(@Id > 0)
			  BEGIN
			    Insert into CandidateJobAlertFrequencyTxn
			    (
			      CandidateJobAlertID,
                  Frequency,
                  FrequencyDay)
			    values
			    (
				   @Id,
			       @Frequency,
                   @FrequencyDay
				)
              END

      END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
        END CATCH;
    END;

GO

