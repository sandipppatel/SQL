
CREATE PROCEDURE[USP_SC_SupportProvider_Get_JobAlertById] 
-- =============================================
/*
Author		 :	ViShakha Thorave
Created date :	30/05/2023
Description  :	Get job Alert 
Parameter	 :	EXEC [USP_SC_SupportProvider_Get_JobAlertById] 48
update script to add multiselect changes in category and remote type
- By Aravindhan on 08-May-2023  
*/
-- =============================================
@JobAlertID INT = 0
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
	
			 BEGIN
			 Declare  @MCount Int, @ACount Int = 0;

			     select  @MCount = Count(1) from [RemoteOptionTypeMaster] where isActive = 1
				 select
				       @ACount = Count(1)
                           FROM SupportProviderJobAlertRemoteOptionTypeTxn O with (nolock)
		                inner join RemoteOptionTypeMaster T with (nolock)
						   on o.RemoteOptionTypeID = t.RemoteOptionTypeID
                        WHERE SupportProviderJobAlertID = @JobAlertID 
                select
			       ja.SupportProviderJobAlertID,
                   ja.CompanyID,
                   ja.AlertName,
                   ja.Email,
				   ja.JobTypeID,
                   ja.Keyword as JobTitle,
                   jf.Frequency,
				   jf.FrequencyDay,
				   case 
				      when(@MCount = @ACount)then 'All'
				   Else
				     (select STUFF((SELECT ', ' + CAST(t.DisplayCaption AS VARCHAR(10)) [text()]
                          FROM SupportProviderJobAlertRemoteOptionTypeTxn O with (nolock)
		                    inner join RemoteOptionTypeMaster T with (nolock) 
						  on o.RemoteOptionTypeID = t.RemoteOptionTypeID
                          WHERE SupportProviderJobAlertID = @JobAlertID 
                           FOR XML PATH(''), TYPE)
                          .value('.','NVARCHAR(MAX)'),1,2,' ')) 
				   End RemoteOptionType, 
                   (select top 1 Radius from SupportProviderJobAlertLocationTxn 
				       where SupportProviderJobAlertID = @JobAlertID) Radius
                   from SupportProviderJobAlert ja with (nolock)
                      left join SupportProviderJobAlertFrequencyTxn jf with (nolock)
                      on Ja.SupportProviderJobAlertID =jf.SupportProviderJobAlertID
			    where ja.SupportProviderJobAlertID = @JobAlertID

			    SELECT 
			         L.StateID
			        ,L.CityID
			        --,JA.CandidateID
			        ,Convert(INT,L.ZIPCode) as ZIPCodeID
			        ,L.CountryID
			       	,ZIPCode=CMZ.CityName+' '+SMZ.StateShortName+' '+ZM.ZIPCode
					,CityName=CITYM.CityName+' '+SMC.StateShortName
					,StateName=SM.StateName+' '+SM.StateShortName
					,SM.StateShortName
					,CM.CountryName
					,CM.CountryShortName
		         FROM SupportProviderJobAlertLocationTxn L WITH(NOLOCK) 
		         inner join SupportProviderJobAlert JA WITH(NOLOCK)
		            ON JA.SupportProviderJobAlertID = L.SupportProviderJobAlertID 
		         LEFT JOIN ZIPCodeMaster ZM WITH(NOLOCK) 
					ON ZM.ZIPCodeID = L.ZIPCode
				 LEFT JOIN CityMaster CMZ WITH(NOLOCK) 
					ON CMZ.CityID=ZM.CityID
				LEFT JOIN StateMaster SMZ WITH(NOLOCK) 
					ON SMZ.StateID=CMZ.StateID
				 LEFT JOIN CityMaster CITYM WITH(NOLOCK) 
					ON CITYM.CityID = L.CityID 
				LEFT JOIN StateMaster SMC WITH(NOLOCK) 
					ON SMC.StateID=CITYM.StateID
				 LEFT JOIN StateMaster SM WITH(NOLOCK) 
					ON SM.StateID = L.StateID 
				 LEFT JOIN CountryMaster CM WITH(NOLOCK) 
					ON CM.CountryID = L.CountryID
		         WHERE JA.SupportProviderJobAlertID =@JobAlertID		        			
			
			SELECT cTxn.SupportProviderJobAlertCategoryTxnID
			,cTxn.CategoryID
			,cTxn.SupportProviderJobAlertID
		FROM SupportProviderJobAlertCategoryTxn cTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID=@JobAlertID

		    SELECT rTxn.SupportProviderJobAlertRemoteOptionTypeTxnID
			,rTxn.RemoteOptionTypeID
			,rTxn.SupportProviderJobAlertID
		FROM SupportProviderJobAlertRemoteOptionTypeTxn rTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID=@JobAlertID
			 END

      END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
        END CATCH;
    END;

GO

