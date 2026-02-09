
CREATE PROCEDURE [USP_AI_GetAll_Forcasting_Requirements] 
--===========================================================
-- Author		: Sunil Jadhav
-- Create date	: 03 August 2022
-- Description	: Get all forcasting Requirements  
-- Parameters	: Exec[dbo].[USP_AI_GetAll_Forcasting_Requirements]
--============================================================
 AS
     BEGIN     
         BEGIN TRY
		       SET NOCOUNT ON

                SELECT DISTINCT CM.ClientName, 
                        RM.RequirementID, 
		        		RM.CreatedDate, 
		        		CAT.CategoryName, 
		        		Job.JobTitleText,  
		        		RM.IsRemoteLocation,
                        CIM.CityName, 
		        		ZP.Latitude, 
		        		ZP.Longitude   			
                    FROM DBO.RequirementMaster RM WITH (NOLOCK)
                    LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                    LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                    LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                    LEFT OUTER JOIN CityMASter CIM WITH (NOLOCK) ON ZCM.CityID = CIM.CityID
                    LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CIM.StateID = SM.StateID
                    LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
                    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                    LEFT OUTER JOIN MSPMaster msp With(NOLOCK) on msp.MSPMasterid = cm.MSPMasterid
                    LEFT OUTER JOIN CategoryMaster CAT With(NOLOCK) on CAT.CategoryId = RM.CategoryId
                    LEFT OUTER JOIN ClubMaster Club With(NOLOCK) on CAT.Clubid = Club.Clubid
                    LEFT OUTER JOIN JobTitleMaster job WITH(NOLOCK) on job.JobTitleId = RM.JobTitleId
                    LEFT OUTER JOIN JobTypeMaster jbt WITH(NOLOCK) on jbt.JobTypeId = RM.JobTypeId
                    LEFT OUTER JOIN AddressMaster Ad WITH (NOLOCK) ON RL.AddressID = AD.AddressID
                    LEFT OUTER JOIN [dbo].[Beta_vw_ZipcodeDetail] ZP WITH (NOLOCK) ON ZP.ZipcodeId  = Ad.ZipcodeId
                    LEFT OUTER JOIN CountryMaster COM WITH (NOLOCK) ON  com.CountryID =sm.CountryID
                    WHERE CAST(RM.CreatedDate as date) between cast('2012-01-01' as date) and cast(GETDATE() as date)
                     And COM.CountryID=1 

           END TRY
        BEGIN CATCH
	   EXEC dbo.uspErrorHandling;
   END CATCH;
 END;

GO

