
CREATE PROCEDURE [Usp_SC_APP_JobSeeker_IU_JobPreferences]
-- =============================================
/*
Author		 :	Toseef Khilji
Created date :	05 Dec 2023
Description  :	Create Job Alert 
Parameter	 :	EXEC [Usp_SC_APP_JobSeeker_IU_JobPreferences] 12
Test1: Test1
Test2: Test2
*/
-- =============================================
@CandidateID INT = 0,
@JobSearchPriorityID INT = 0,
@TravelID INT = 0,
@Relocation BIT = 0,
@IsRelyOnPublicTransportation BIT = 0,
@MinSalary NUMERIC(18,2),
@IsNegotiable BIT = 0,
@PayRateTypeID INT = NULL,
@CurrencyID INT = NULL,
@CompanyID INT = 1,
@CandidateVoluntaryDisclosureTxnID INT=0,
@DisabilityID INT=0,
@SupportContactName VARCHAR(50)=NULL,
@SupportContactPhone VARCHAR(50)=NULL,
@Relationship VARCHAR(50)=NULL,
@SupportContactEmail VARCHAR(255)=NULL,
@IsAuthorizeToDiscuss BIT=0,

@JobTypeIds Varchar(500) = null,
@CategoryIds Varchar(500) = null,
@WorkTypeIds Varchar(500) = null,
@DesiredJobTitleIds Varchar(500) = null,

@StateLocation Varchar(1000) = null,
@CityLocation Varchar(1000) = null,
@ZIPCodeLocation Varchar(100) = null,
@CountryLocation Varchar(1000) = null

AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		
		IF(@CandidateID>0)
			BEGIN
				UPDATE CandidateMaster SET Relocation=@Relocation WHERE CandidateID=@CandidateID
				--Job Search priority
				IF(@JobSearchPriorityID>0)
					BEGIN
						IF NOT EXISTS(Select 1 FROM CandidateJobSearchPriority WITH(NOLOCK) WHERE CandidateID=@CandidateID)
							BEGIN
								INSERT INTO CandidateJobSearchPriority(JobSearchPriorityID,CandidateID,CompanyID)
								VALUES(@JobSearchPriorityID,@CandidateID,@CompanyID)
							END
						ELSE
							BEGIN
								UPDATE CandidateJobSearchPriority
									SET JobSearchPriorityID=@JobSearchPriorityID
								WHERE CandidateID=@CandidateID
							END
					END
				ELSE
					BEGIN
						DELETE FROM CandidateJobSearchPriority WHERE CandidateID=@CandidateID
					END

				--CandidateSalary
				IF @CurrencyID=0
					BEGIN
						SET @CurrencyID=NULL
					END
				IF @PayRateTypeID =0
					BEGIN
						SET @PayRateTypeID=NULL
					END
				IF NOT EXISTS(SELECT 1 FROM CandidateSalary WITH(NOLOCK) WHERE CandidateID=@CandidateID)
					BEGIN
						INSERT INTO CandidateSalary(MinSalary,IsNegotiable,PayRateTypeID,CandidateID,CompanyID,CurrencyID)
						VALUES(@MinSalary,@IsNegotiable,@PayRateTypeID,@CandidateID,@CompanyID,@CurrencyID)
					END
				ELSE
					BEGIN
						UPDATE CandidateSalary
							SET 
                            MinSalary=@MinSalary,
                            IsNegotiable=@IsNegotiable,
                            PayRateTypeID=@PayRateTypeID,
                            CandidateID=@CandidateID,
                            CurrencyID=@CurrencyID
						 WHERE CandidateID=@CandidateID
					END

				--CandidateTravel
				IF(@TravelID=0)
					BEGIN
						SET @TravelID=NULL
					END
				IF NOT EXISTS(SELECT 1 FROM CandidateTravel WITH(NOLOCK) WHERE CandidateID=@CandidateID)
					BEGIN
						INSERT INTO CandidateTravel(TravelID,CandidateID,CompanyID,IsRelyOnPublicTransportation)
						VALUES(@TravelID,@CandidateID,@CompanyID,@IsRelyOnPublicTransportation)
					END
				ELSE
					BEGIN
						UPDATE CandidateTravel
							SET TravelID=@TravelID
							,IsRelyOnPublicTransportation=@IsRelyOnPublicTransportation							
						 WHERE CandidateID=@CandidateID
					END

            IF (@CandidateID>0 AND @DisabilityID>0 )
                BEGIN
                    IF(@CandidateVoluntaryDisclosureTxnID=0)
                        BEGIN
                            INSERT INTO CandidateVoluntaryDisclosureTxn(CandidateID,DisabilityID,SupportContactName,SupportContactPhone,Relationship,SupportContactEmail,IsAuthorizeToDiscuss,CompanyID)
                            VALUES(@CandidateID,@DisabilityID,@SupportContactName,@SupportContactPhone,@Relationship,@SupportContactEmail,@IsAuthorizeToDiscuss,@CompanyID)
                        END
                    ELSE
                        BEGIN
                            UPDATE CandidateVoluntaryDisclosureTxn
                            SET DisabilityID=@DisabilityID
                                ,SupportContactName=@SupportContactName
                                ,SupportContactPhone=@SupportContactPhone
                                ,Relationship=@Relationship
                                ,SupportContactEmail=@SupportContactEmail
                                ,IsAuthorizeToDiscuss=@IsAuthorizeToDiscuss
                            WHERE CandidateVoluntaryDisclosureTxnID=@CandidateVoluntaryDisclosureTxnID
                                AND CandidateID=@CandidateID
                        END					
            END
			--Job Types Txn

            DELETE FROM CandidateJobtypeTxn WHERE CandidateID=@CandidateID
            IF COALESCE(@JobTypeIds, '') <> ''
            BEGIN
                INSERT INTO CandidateJobtypeTxn(CandidateID,JobTypeID,CompanyID)
                SELECT @CandidateID, [Value], @CompanyID FROM String_Split(@JobTypeIds, ',');
            END

			--CandidateCategoryTxn

            DELETE FROM CandidateCategoryTxn WHERE CandidateID=@CandidateID
            IF COALESCE(@CategoryIDs, '') <> ''
            BEGIN
                INSERT INTO CandidateCategoryTxn(CandidateID,CandidateCategoryMasterID)
                SELECT @CandidateID, [Value] FROM String_Split(@CategoryIDs, ',');
            END

			--CandidateWorkTypeTxn

            DELETE FROM CandidateWorkTypeTxn WHERE CandidateID=@CandidateID
            IF COALESCE(@WorkTypeIDs, '') <> ''
            BEGIN
                INSERT INTO CandidateWorkTypeTxn(CandidateID,RemoteOptionTypeID)
                SELECT @CandidateID, [Value] FROM String_Split(@WorkTypeIDs, ',');
            END

			--Desired Job Title


            DELETE FROM CandidateDesiredJobTitleTxn WHERE CandidateID=@CandidateID
            IF COALESCE(@DesiredJobTitleIds, '') <> ''
            BEGIN
                INSERT INTO CandidateDesiredJobTitleTxn(CandidateID,JobTitleID)
                SELECT @CandidateID, [Value] FROM String_Split(@DesiredJobTitleIds, ',');
            END

			-- Location
            DELETE FROM CandidateRelocation WHERE CandidateID=@CandidateID

            IF COALESCE(@StateLocation, '') <> ''
            BEGIN
                INSERT INTO CandidateRelocation(CandidateID,StateID,CompanyID)
                SELECT @CandidateID, [Value], @CompanyID FROM String_Split(@StateLocation, ',');
            END

            IF COALESCE(@CityLocation, '') <> ''
            BEGIN
                INSERT INTO CandidateRelocation(CandidateID,CityID,CompanyID)
                SELECT @CandidateID, [Value], @CompanyID FROM String_Split(@CityLocation, ',');
            END

            IF COALESCE(@CountryLocation, '') <> ''
            BEGIN
                INSERT INTO CandidateRelocation(CandidateID,CountryID,CompanyID)
                SELECT @CandidateID, [Value], @CompanyID FROM String_Split(@CountryLocation, ',');
            END

            IF COALESCE(@ZIPCodeLocation, '') <> ''
            BEGIN   
                INSERT INTO CandidateRelocation(CandidateID,ZIPCodeID,CompanyID)
                SELECT @CandidateID, [Value], @CompanyID FROM String_Split(@ZIPCodeLocation,',');
            END
		END

        DECLARE @Status BIT = 1;
        SELECT @Status as [Status], 'Preferences successfully saved.' AS [Message];

    END TRY
    BEGIN CATCH
		SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 200);
        EXEC dbo.uspErrorHandling; 
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

