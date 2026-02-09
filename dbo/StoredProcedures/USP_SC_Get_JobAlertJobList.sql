
CREATE PROCEDURE [USP_SC_Get_JobAlertJobList] 
-- =============================================
/*
Author		 :	Vishakha thorave
Created date :	25th April 2022
Description  :	Get JobAlert Job List
Parameter	 :	EXEC [USP_SC_Get_JobAlertJobList] 1,10,94,12279
*/
-- =============================================
@PageNo INT= 1,
@PageSize INT= 10,
@JobAlertId Int = 0,
@CandidateId Int = 0
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
				DECLARE  @FirstRecord int	
	     	    SET @FirstRecord = (@PageNo - 1) * @PageSize;
				DECLARE @TotalCount int = 0;
				  DECLARE @tblRequirements AS TABLE
			  	  (
				    ID INT IDENTITY(1, 1),
			  	  	RId INT
			  	   );
   			  
                 INSERT INTO @tblRequirements(RId)
                  select  
				     Rm.RequirementID				   
                       from CandidateRequirementActivityTxn T with (nolock)
			        inner join CandidateJobAlert JA with (nolock)
			             on JA.CandidateID = T.CandidateID
                    inner join RequirementMaster RM with (nolock)
			              on RM.RequirementID = T.RequirementID
			        LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			              ON RL.RequirementID = rm.RequirementID
			        LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			              ON vw_add.AddressID=RL.AddressID
			        where JA.CandidateJobAlertID =@JobAlertId And 
			              vw_add.StateID in (
			                       select StateID from CandidateJobAlertLocationTxn 
			        			   where CandidateJobAlertID =@JobAlertId)
	             Union all
	              select 
				     Rm.RequirementID			  
                       from CandidateRequirementActivityTxn T with (nolock)
			      inner join CandidateJobAlert JA with (nolock)
			            on JA.CandidateID = T.CandidateID
                  inner join RequirementMaster RM with (nolock)
			            on RM.RequirementID = T.RequirementID
			      LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			            ON RL.RequirementID = rm.RequirementID
			      LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			            ON vw_add.AddressID=RL.AddressID
			      where JA.CandidateJobAlertID =@JobAlertId And 
			            vw_add.CityID in (
			  	               select CityID from CandidateJobAlertLocationTxn 
			  	  	           where CandidateJobAlertID =@JobAlertId)
			      
	             Union all
	               select 
			      	   Rm.RequirementID	 
                   from CandidateRequirementActivityTxn T with (nolock)
			       inner join CandidateJobAlert JA with (nolock)
			             on JA.CandidateID = T.CandidateID
                   inner join RequirementMaster RM with (nolock)
			             on RM.RequirementID = T.RequirementID
			       LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			             ON RL.RequirementID = rm.RequirementID
			       LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			             ON vw_add.AddressID=RL.AddressID
			       where JA.CandidateJobAlertID =@JobAlertId And 
			             vw_add.CountryID in (
			                  select CountryID from CandidateJobAlertLocationTxn
			      		      where CandidateJobAlertID =@JobAlertId)
	             Union all
	               select 
			      	   Rm.RequirementID				   
                   from CandidateRequirementActivityTxn T with (nolock)
			       inner join CandidateJobAlert JA with (nolock)
			             on JA.CandidateID = T.CandidateID
                   inner join RequirementMaster RM with (nolock)
			             on RM.RequirementID = T.RequirementID			
			       LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			             ON RL.RequirementID = rm.RequirementID
			       LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			             ON vw_add.AddressID=RL.AddressID
			       where JA.CandidateJobAlertID =@JobAlertId And 
			             vw_add.ZIPCodeID in (
			                   select ZIPCode from CandidateJobAlertLocationTxn WITH (NOLOCK)
			      	           where CandidateJobAlertID =@JobAlertId)
			       order by rm.RequirementID 
		        
                 select @TotalCount = Count(1) from @tblRequirements
			     select
				      JT.JobTitleText
			          ,JTM.JobTypeText
				      ,OTM.DisplayCaption RemoteOptionType
				      ,Rm.RequirementDuration
				      ,Rm.RequirementID
				      ,DM.DepartmentName
				      ,CM.ClientName
				      ,vw_Add.BaseAddress as Location
				      ,RM.CreatedDate 
				      ,CM.ClientID
					  ,@TotalCount TotalCount
				      ,(select top 1 JobActivityDate 
					         from CandidateRequirementActivityTxn RA WITH (NOLOCK)
				         where RA.CandidateID = @CandidateId 
						     and RA.RequirementID = RM.RequirementID
				         order by JobActivityDate desc) ViewDate
                from @tblRequirements T 
                INNER JOIN RequirementMaster RM with (nolock)
			          on RM.RequirementID = T.RID
			    LEFT JOIN JobTitleMaster JT with (nolock) 
			          on JT.JobTitleID = RM.JobTitleID
			    LEFT JOIN JobTypeMaster JTM with (nolock) 
			          on JTM.JobTypeID = RM.JobTypeID
			    LEFT JOIN RemoteOptionTypeMaster OTM with (nolock) 
			          on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
			    LEFT JOIN DepartmentMaster DM with (nolock) 
			          on DM.DepartmentID = RM.DepartmentID
			    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) 
			          ON CM.ClientID = RM.ClientID
			    LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			          ON RL.RequirementID = rm.RequirementID
			    LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			          ON vw_add.AddressID=RL.AddressID
					    order by rm.RequirementID 
			    Offset @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY 	


			-- select JT.JobTitleText
			--       ,JTM.JobTypeText
			--	   ,OTM.DisplayCaption RemoteOptionType
			--	   ,Rm.RequirementDuration
			--	   ,Rm.RequirementID
			--	   ,DM.DepartmentName
			--	   ,CM.ClientName
			--	   ,vw_Add.BaseAddress as Location
			--	   ,RM.CreatedDate 
			--	   ,CM.ClientID
			--	   ,(select top 1 JobActivityDate from CandidateRequirementActivityTxn RA 
			--	      where RA.CandidateID = T.CandidateID and RA.RequirementID = T.RequirementID
			--	      order by JobActivityDate desc) ViewDate
   --          from CandidateRequirementActivityTxn T with (nolock)
			-- inner join CandidateJobAlert JA with (nolock)
			--      on JA.CandidateID = T.CandidateID
   --          inner join RequirementMaster RM with (nolock)
			--       on RM.RequirementID = T.RequirementID
			-- left join JobTitleMaster JT with (nolock) 
			--       on JT.JobTitleID = RM.JobTitleID
			-- left join JobTypeMaster JTM with (nolock) 
			--       on JTM.JobTypeID = RM.JobTypeID
			-- left join RemoteOptionTypeMaster OTM with (nolock) 
			--       on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
			-- left join DepartmentMaster DM with (nolock) 
			--       on DM.DepartmentID = RM.DepartmentID
			-- LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) 
			--       ON CM.ClientID = RM.ClientID
			-- LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			--       ON RL.RequirementID = rm.RequirementID
			-- LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			--       ON RL.AddressID = AM.AddressID
			-- LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			--       ON vw_add.AddressID=AM.AddressID
			--   where JA.CandidateJobAlertID =@JobAlertId And 
			--   vw_add.StateID in (
			--                select StateID from CandidateJobAlertLocationTxn 
			-- 			   where CandidateJobAlertID =@JobAlertId)
	  --Union all
	  --        select JT.JobTitleText
			--       ,JTM.JobTypeText
			--	   ,OTM.DisplayCaption RemoteOptionType
			--	   ,Rm.RequirementDuration
			--	   ,Rm.RequirementID
			--	   ,DM.DepartmentName
			--	   ,CM.ClientName
			--	   ,vw_Add.BaseAddress as Location
			--	   ,RM.CreatedDate 
			--	   ,CM.ClientID
			--	   ,(select top 1 JobActivityDate from CandidateRequirementActivityTxn RA 
			--	      where RA.CandidateID = T.CandidateID and RA.RequirementID = T.RequirementID
			--	      order by JobActivityDate desc) ViewDate
   --           from CandidateRequirementActivityTxn T with (nolock)
			--  inner join CandidateJobAlert JA with (nolock)
			--        on JA.CandidateID = T.CandidateID
   --           inner join RequirementMaster RM with (nolock)
			--        on RM.RequirementID = T.RequirementID
			--  left join JobTitleMaster JT with (nolock) 
			--        on JT.JobTitleID = RM.JobTitleID
			--  left join JobTypeMaster JTM with (nolock) 
			--        on JTM.JobTypeID = RM.JobTypeID
			--  left join RemoteOptionTypeMaster OTM with (nolock) 
			--        on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
			--  left join DepartmentMaster DM with (nolock) 
			--        on DM.DepartmentID = RM.DepartmentID
			--  LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) 
			--        ON CM.ClientID = RM.ClientID
			--  LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			--        ON RL.RequirementID = rm.RequirementID
			--  LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			--        ON RL.AddressID = AM.AddressID
			--  LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			--        ON vw_add.AddressID=AM.AddressID
			--    where JA.CandidateJobAlertID =@JobAlertId And 
			--    vw_add.CityID in (
			--	       select CityID from CandidateJobAlertLocationTxn 
			--		   where CandidateJobAlertID =@JobAlertId)
			  
	  --Union all
	  --       select JT.JobTitleText
			--       ,JTM.JobTypeText
			--	   ,OTM.DisplayCaption RemoteOptionType
			--	   ,Rm.RequirementDuration
			--	   ,Rm.RequirementID
			--	   ,DM.DepartmentName
			--	   ,CM.ClientName
			--	   ,vw_Add.BaseAddress as Location
			--	   ,RM.CreatedDate 
			--	   ,CM.ClientID
			--	   ,(select top 1 JobActivityDate from CandidateRequirementActivityTxn RA 
			--	      where RA.CandidateID = T.CandidateID and RA.RequirementID = T.RequirementID
			--	      order by JobActivityDate desc) ViewDate
   --          from CandidateRequirementActivityTxn T with (nolock)
			-- inner join CandidateJobAlert JA with (nolock)
			--       on JA.CandidateID = T.CandidateID
   --          inner join RequirementMaster RM with (nolock)
			--       on RM.RequirementID = T.RequirementID
			-- left join JobTitleMaster JT with (nolock) 
			--       on JT.JobTitleID = RM.JobTitleID
			-- left join JobTypeMaster JTM with (nolock) 
			--       on JTM.JobTypeID = RM.JobTypeID
			-- left join RemoteOptionTypeMaster OTM with (nolock) 
			--       on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
			-- left join DepartmentMaster DM with (nolock) 
			--       on DM.DepartmentID = RM.DepartmentID
			-- LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) 
			--       ON CM.ClientID = RM.ClientID
			-- LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			--       ON RL.RequirementID = rm.RequirementID
			-- LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			--       ON RL.AddressID = AM.AddressID
			-- LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			--       ON vw_add.AddressID=AM.AddressID
			--   where JA.CandidateJobAlertID =@JobAlertId And 
			--   vw_add.CountryID in (
			--            select CountryID from CandidateJobAlertLocationTxn
			--		    where CandidateJobAlertID =@JobAlertId)
	  --Union all
	  --       select JT.JobTitleText
			--       ,JTM.JobTypeText
			--	   ,OTM.DisplayCaption RemoteOptionType
			--	   ,Rm.RequirementDuration
			--	   ,Rm.RequirementID
			--	   ,DM.DepartmentName
			--	   ,CM.ClientName
			--	   ,vw_Add.BaseAddress as Location
			--	   ,RM.CreatedDate 
			--	   ,CM.ClientID
			--	   ,(select top 1 JobActivityDate from CandidateRequirementActivityTxn RA 
			--	      where RA.CandidateID = T.CandidateID and RA.RequirementID = T.RequirementID
			--	      order by JobActivityDate desc) ViewDate
   --          from CandidateRequirementActivityTxn T with (nolock)
			-- inner join CandidateJobAlert JA with (nolock)
			--       on JA.CandidateID = T.CandidateID
   --          inner join RequirementMaster RM with (nolock)
			--       on RM.RequirementID = T.RequirementID
			-- left join JobTitleMaster JT with (nolock) 
			--       on JT.JobTitleID = RM.JobTitleID
			-- left join JobTypeMaster JTM with (nolock) 
			--       on JTM.JobTypeID = RM.JobTypeID
			-- left join RemoteOptionTypeMaster OTM with (nolock) 
			--       on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
			-- left join DepartmentMaster DM with (nolock) 
			--       on DM.DepartmentID = RM.DepartmentID
			-- LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) 
			--       ON CM.ClientID = RM.ClientID
			-- LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			--       ON RL.RequirementID = rm.RequirementID
			-- LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			--       ON RL.AddressID = AM.AddressID
			-- LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			--       ON vw_add.AddressID=AM.AddressID
			--   where JA.CandidateJobAlertID =@JobAlertId And 
			--   vw_add.ZIPCodeID in (
			--       select ZIPCode from CandidateJobAlertLocationTxn 
			--	   where CandidateJobAlertID =@JobAlertId)
			--	    order by rm.RequirementID 
			-- Offset @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY 			 
      END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
        END CATCH;
    END;

GO

