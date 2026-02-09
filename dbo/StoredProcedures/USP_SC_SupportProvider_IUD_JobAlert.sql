
CREATE PROCEDURE[USP_SC_SupportProvider_IUD_JobAlert] 
-- =============================================
/*
Author		 :	Vishakha thorave
Created date :	29/05/2023
Description  :	Insert/update Job Alert
Parameter	 :	EXEC [USP_SC_SupportProvider_IUD_JobAlert]
*/
-- =============================================
@JobAlertID Int = 0,
@UserID INT = 0,
@CompanyID INT = 0,
@AlertName Varchar(100) = null,
@Email Varchar(100) = null,
@Keyword Varchar(100) = null,
@RemoteOptionTypeTxns TT_SC_GenericTypeTxn READONLY,
@CategoryTxns TT_SC_GenericTypeTxn READONLY,
@JobTypeID  INT = 0,
@StateLocation Varchar(1000) = null,
@CityLocation Varchar(1000) = null,
@ZIPCodeLocation Varchar(100) = null,
@CountryLocation Varchar(1000) = null,
@Radius INT = 0,
@Frequency Varchar(100) = null,
@FrequencyDay Varchar(100) = null

AS
    BEGIN
        BEGIN TRY
          SET NOCOUNT ON;

				delete from SupportProviderJobAlertLocationTxn where SupportProviderJobAlertID = @JobAlertID

		        IF(@JobAlertID = 0)
		           BEGIN
						Insert into SupportProviderJobAlert
					   (
						   UserID,
						   AlertName,
						   Email,
						   Keyword,
						   CompanyID,
						   JobTypeID)                     
					   values
						(
						   @UserID,
						   @AlertName,
						   @Email,
						   @Keyword,
						   @CompanyID,
						   @JobTypeID
						   )                   					 
						SET @JobAlertID=(SELECT IDENT_CURRENT('SupportProviderJobAlert'))
						Insert into SupportProviderJobAlertFrequencyTxn
						(
						  SupportProviderJobAlertID,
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
						Update SupportProviderJobAlert Set
							AlertName = @AlertName,
							Email= @Email,
							Keyword = @Keyword,
							JobTypeID = @JobTypeID               
						where 
							SupportProviderJobAlertID = @JobAlertID

						Update SupportProviderJobAlertFrequencyTxn Set
							Frequency =@Frequency,
							FrequencyDay = @FrequencyDay
						where 
							SupportProviderJobAlertID = @JobAlertID
					END
			    IF(@JobAlertID > 0)
					BEGIN
			
						INSERT INTO SupportProviderJobAlertLocationTxn(SupportProviderJobAlertID,Radius,StateId)
						SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@StateLocation, ',');
	        
						INSERT INTO SupportProviderJobAlertLocationTxn(SupportProviderJobAlertID,Radius,CityID)
						SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@CityLocation, ',');
			
						INSERT INTO SupportProviderJobAlertLocationTxn(SupportProviderJobAlertID,Radius,CountryID)
						SELECT @JobAlertID, @Radius, [Value] FROM String_Split(@CountryLocation, ',');
			
						INSERT INTO SupportProviderJobAlertLocationTxn(SupportProviderJobAlertID,Radius,ZIPCode)
						SELECT @JobAlertID, @Radius,[Value] FROM String_Split(@ZIPCodeLocation,',');
					END
			 IF(@JobAlertID > 0)
					BEGIN
						DELETE FROM SupportProviderJobAlertRemoteOptionTypeTxn WHERE SupportProviderJobAlertID=@JobAlertID
						AND RemoteOptionTypeID NOT IN(SELECT ID  FROM @RemoteOptionTypeTxns)

						INSERT INTO SupportProviderJobAlertRemoteOptionTypeTxn(SupportProviderJobAlertID,RemoteOptionTypeID)
						SELECT @JobAlertID,ID FROM @RemoteOptionTypeTxns
						WHERE ID NOT IN(SELECT RemoteOptionTypeID FROM SupportProviderJobAlertRemoteOptionTypeTxn WHERE SupportProviderJobAlertID=@JobAlertID)

						DELETE FROM SupportProviderJobAlertCategoryTxn WHERE SupportProviderJobAlertID=@JobAlertID
						AND CategoryID NOT IN(SELECT ID  FROM @CategoryTxns)

						INSERT INTO SupportProviderJobAlertCategoryTxn(SupportProviderJobAlertID,CategoryID)
						SELECT @JobAlertID,ID FROM @CategoryTxns
						WHERE ID NOT IN(SELECT CategoryID FROM SupportProviderJobAlertCategoryTxn WHERE SupportProviderJobAlertID=@JobAlertID)

				END		

			    select @JobAlertID;
        END TRY
        BEGIN CATCH
        EXEC uspErrorHandling;
        END CATCH;
    END;

GO

