
CREATE PROCEDURE [USP_SC_APP_IU_JobAlert] 
-- =============================================
/*
Author		 :	Toseef Khilji
Created date :	23 Nov 2023
Description  :	Create Job Alert 
Parameter	 :	EXEC [USP_SC_APP_IU_JobAlert] 12
*/
-- =============================================
@JobAlertID Int = 0,
@CandidateID INT = 0,
@AlertName Varchar(100) =null,
@Email Varchar(100) =null,
@Keyword Varchar(100) =null,
@RemoteOptionIDs  VARCHAR(255) = NULL,
@CategoryIDs  VARCHAR(255) = NULL,
@JobTypeID  INT = 0,
@StateLocation Varchar(1000) =null,
@CityLocation Varchar(1000) =null,
@ZIPCodeLocation Varchar(100) =null,
@CountryLocation Varchar(1000) =null,
@Radius INT = 0,
@Frequency Varchar(100) =null,
@FrequencyDay Varchar(100) =null
AS
    BEGIN
        BEGIN TRY
          SET NOCOUNT ON;
		    IF(@JobTypeID = 0)
			BEGIN
			 Set @JobTypeID = null
			END

				delete CandidateJobAlertLocationTxn where CandidateJobAlertID = @JobAlertID

		        IF(@JobAlertID = 0)
		           BEGIN
						Insert into CandidateJobAlert
					   (
						   CandidateID,
						   AlertName,
						   Email,
						   Keyword,
						   JobTypeID)                     
					   values
						(
						   @CandidateID,
						   @AlertName,
						   @Email,
						   @Keyword,
						   @JobTypeID
						   )                   					 
						SET @JobAlertID=(SELECT IDENT_CURRENT('CandidateJobAlert'))
						Insert into CandidateJobAlertFrequencyTxn
						(
						  CandidateJobAlertID,
						  Frequency,
						  FrequencyDay)
						values
						(
						   @JobAlertID,
						   @Frequency,
						   @FrequencyDay
						)
                   END
			    Else  
					BEGIN
						Update CandidateJobAlert Set
							AlertName = @AlertName,
							Email= @Email,
							Keyword = @Keyword,
							JobTypeID = @JobTypeID                    
						where 
							CandidateJobAlertID = @JobAlertID

						Update CandidateJobAlertFrequencyTxn Set
							Frequency =@Frequency,
							FrequencyDay = @FrequencyDay
						where 
							CandidateJobAlertID = @JobAlertID
					END
			    IF(@JobAlertID > 0)
					BEGIN
			
                        IF COALESCE(@StateLocation, '') <> ''
                        BEGIN
                            INSERT INTO CandidateJobAlertLocationTxn(CandidateJobAlertID,Radius,StateId)
                            SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@StateLocation, ',');
                        END

                        IF COALESCE(@CityLocation, '') <> ''
                        BEGIN
                            INSERT INTO CandidateJobAlertLocationTxn(CandidateJobAlertID,Radius,CityID)
                            SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@CityLocation, ',');
			            END

                        IF COALESCE(@CountryLocation, '') <> ''
                        BEGIN
                            INSERT INTO CandidateJobAlertLocationTxn(CandidateJobAlertID,Radius,CountryID)
                            SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@CountryLocation, ',');
                        END

                        IF COALESCE(@ZIPCodeLocation, '') <> ''
                        BEGIN   
                            INSERT INTO CandidateJobAlertLocationTxn(CandidateJobAlertID,Radius,ZIPCode)
                            SELECT @JobAlertID, @Radius,[Value] FROM String_Split(@ZIPCodeLocation,',');
                        END
					END

			 IF(@JobAlertID > 0)
				BEGIN                    	
                    DELETE FROM CandidateJobAlertRemoteOptionTypeTxn WHERE CandidateJobAlertID = @JobAlertID;
                    
                    IF COALESCE(@RemoteOptionIDs, '') <> ''
                    BEGIN
                        INSERT INTO CandidateJobAlertRemoteOptionTypeTxn (CandidateJobAlertID,RemoteOptionTypeID)
                        SELECT @JobAlertID, CAST([Value] AS INT)
                        FROM dbo.String_Split(@RemoteOptionIDs, ',');
                    END;


                    DELETE FROM CandidateJobAlertCategoryTxn WHERE CandidateJobAlertID = @JobAlertID;
                    
                    IF COALESCE(@CategoryIDs, '') <> ''
                    BEGIN
                        INSERT INTO CandidateJobAlertCategoryTxn (CandidateJobAlertID,CategoryID)
                        SELECT @JobAlertID, CAST([Value] AS INT)
                        FROM dbo.String_Split(@CategoryIDs, ',');
                    END;
                END		
                DECLARE @Status BIT = 1;
                SELECT @Status as [Status], 'Job Alert successfully saved.' AS [Message], @JobAlertID as JobAlertID;

        END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
             SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0,215);
        END CATCH;
    END;

GO

